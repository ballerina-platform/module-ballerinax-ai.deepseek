// Copyright (c) 2025 WSO2 LLC (http://www.wso2.com).
//
// WSO2 LLC. licenses this file to you under the Apache License,
// Version 2.0 (the "License"); you may not use this file except
// in compliance with the License.
// You may obtain a copy of the License at
//
// http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing,
// software distributed under the License is distributed on an
// "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
// KIND, either express or implied.  See the License for the
// specific language governing permissions and limitations
// under the License.

import ballerina/ai;
import ballerina/ai.observe;
import ballerina/http;

type ResponseSchema record {|
    map<json> schema;
    boolean isOriginallyJsonObject = true;
|};

const JSON_CONVERSION_ERROR = "FromJsonStringError";
const CONVERSION_ERROR = "ConversionError";
const ERROR_MESSAGE = "Error occurred while attempting to parse the response from the " +
    "LLM as the expected type. Retrying and/or validating the prompt could fix the response.";
const RESULT = "result";
const GET_RESULTS_TOOL = "getResults";
const FUNCTION = "function";
const NO_RELEVANT_RESPONSE_FROM_THE_LLM = "No relevant response from the LLM";

isolated function generateJsonObjectSchema(map<json> schema) returns ResponseSchema {
    string[] supportedMetaDataFields = ["$schema", "$id", "$anchor", "$comment", "title", "description"];

    if schema["type"] == "object" {
        return {schema};
    }

    map<json> updatedSchema = map from var [key, value] in schema.entries()
        where supportedMetaDataFields.indexOf(key) is int
        select [key, value];

    updatedSchema["type"] = "object";
    map<json> content = map from var [key, value] in schema.entries()
        where supportedMetaDataFields.indexOf(key) !is int
        select [key, value];

    updatedSchema["properties"] = {[RESULT]: content};

    return {schema: updatedSchema, isOriginallyJsonObject: false};
}

isolated function parseResponseAsType(string resp,
        typedesc<anydata> expectedResponseTypedesc, boolean isOriginallyJsonObject) returns anydata|error {
    if !isOriginallyJsonObject {
        map<json> respContent = check resp.fromJsonStringWithType();
        anydata|error result = trap respContent[RESULT].fromJsonWithType(expectedResponseTypedesc);
        if result is error {
            return handleParseResponseError(result);
        }
        return result;
    }

    anydata|error result = resp.fromJsonStringWithType(expectedResponseTypedesc);
    if result is error {
        return handleParseResponseError(result);
    }
    return result;
}

isolated function getExpectedResponseSchema(typedesc<anydata> expectedResponseTypedesc) returns ResponseSchema|ai:Error {
    // Restricted at compile-time for now.
    typedesc<json> td = checkpanic expectedResponseTypedesc.ensureType();
    return generateJsonObjectSchema(check generateJsonSchemaForTypedescAsJson(td));
}

isolated function getGetResultsToolChoice() returns DeepSeekToolChoice => {
    'type: FUNCTION,
    'function: {
        name: GET_RESULTS_TOOL
    }
};

isolated function getGetResultsTool(map<json> parameters) returns DeepseekTool[] =>
    [
    {
        'type: FUNCTION,
        'function: {
            name: GET_RESULTS_TOOL,
            parameters: parameters,
            description: "Tool to call with the response from a large language model (LLM) for a user prompt."
        }
    }
];

isolated function generateChatCreationContent(ai:Prompt prompt) returns string|ai:Error {
    string[] & readonly strings = prompt.strings;
    anydata[] insertions = prompt.insertions;
    string promptStr = strings[0];
    foreach int i in 0 ..< insertions.length() {
        string str = strings[i + 1];
        anydata insertion = insertions[i];

        if insertion is ai:TextDocument|ai:TextChunk {
            promptStr += insertion.content + " " + str;
            continue;
        }

        if insertion is (ai:TextDocument|ai:TextChunk)[] {
            foreach ai:TextDocument|ai:TextChunk doc in insertion {
                promptStr += doc.content + " ";
            }
            promptStr += str;
            continue;
        }

        if insertion is ai:Document {
            return error ai:Error("Only Text Documents are currently supported.");
        }

        promptStr += insertion.toString() + str;
    }
    return promptStr.trim();
}

isolated function handleParseResponseError(error chatResponseError) returns error {
    string msg = chatResponseError.message();
    if msg.includes(JSON_CONVERSION_ERROR) || msg.includes(CONVERSION_ERROR) {
        return error(string `${ERROR_MESSAGE}`, detail = chatResponseError);
    }
    return chatResponseError;
}

const LENGTH_FINISH_REASON = "length";
const TOKEN_LIMIT_REACHED_ERROR = "The model reached the maximum number of tokens before completing the response. " +
    "Increase `maxTokens`, or leave it unset to use the model's default limit.";
const BLANK_JSON_OUTPUT_ERROR = "The model returned blank content in the JSON output mode. " +
    "Retrying the request could fix the response.";
const INVALID_JSON_OUTPUT_ERROR = "The model returned content that is not a valid JSON object in the JSON output mode";

# Resolves the thinking mode of the requests. The resolved mode is always sent with the requests, so that the
# behaviour does not depend on the default mode of the model. The `thinking` configuration takes precedence over
# `reasoningEffort`. When neither is set, thinking is disabled, except for the legacy `deepseek-reasoner` model.
#
# + modelType - The DeepSeek model name
# + thinking - Enables or disables the thinking mode
# + reasoningEffort - The reasoning effort in thinking mode
# + return - The thinking mode of the requests
isolated function resolveThinking(DEEPSEEK_MODEL_NAMES modelType, Thinking? thinking,
        ReasoningEffort? reasoningEffort) returns Thinking {
    if thinking is Thinking {
        return thinking;
    }
    if reasoningEffort is ReasoningEffort {
        return reasoningEffort == EFFORT_NONE ? THINKING_DISABLED : THINKING_ENABLED;
    }
    return modelType == "deepseek-reasoner" ? THINKING_ENABLED : THINKING_DISABLED;
}

# Creates a chat completion request with the given configurations.
# The temperature is sent only in non-thinking mode, since it has no effect in thinking mode.
#
# + modelType - The DeepSeek model name
# + messages - The messages of the request
# + maxTokens - The maximum number of tokens in the response, or `()` to use the model's default
# + temperature - The temperature for controlling randomness in the model's output
# + thinking - The thinking mode of the request
# + reasoningEffort - The reasoning effort in thinking mode
# + return - The chat completion request
isolated function createChatCompletionRequest(DEEPSEEK_MODEL_NAMES modelType, DeepSeekChatRequestMessages[] messages,
        int? maxTokens, decimal temperature, Thinking thinking, ReasoningEffort? reasoningEffort)
        returns DeepSeekChatCompletionRequest {
    DeepSeekChatCompletionRequest request = {model: modelType, messages, thinking: {'type: thinking}};
    if maxTokens is int {
        request.max_tokens = maxTokens;
    }
    if thinking == THINKING_DISABLED {
        request.temperature = temperature;
    } else if reasoningEffort is ReasoningEffort {
        request.reasoning_effort = reasoningEffort;
    }
    return request;
}

isolated function getJsonOutputInstruction(map<json> schema) returns string =>
    string `Respond only with a valid json object that conforms to the following JSON schema, without any other text.
For example, for a JSON schema with an integer property named "result", respond with {"result": 4}.
JSON schema:
${schema.toJsonString()}`;

isolated function generateLlmResponse(http:Client llmClient, int? maxTokens, DEEPSEEK_MODEL_NAMES modelType,
        decimal temperature, Thinking thinking, ReasoningEffort? reasoningEffort, ai:Prompt prompt,
        typedesc<json> expectedResponseTypedesc) returns anydata|ai:Error {
    observe:GenerateContentSpan span = observe:createGenerateContentSpan(modelType);
    span.addProvider("deepseek");

    string content;
    ResponseSchema responseSchema;
    do {
        content = check generateChatCreationContent(prompt);
        responseSchema = check getExpectedResponseSchema(expectedResponseTypedesc);
    } on fail ai:Error err {
        span.close(err);
        return err;
    }

    DeepSeekChatCompletionRequest request = createChatCompletionRequest(modelType, [], maxTokens, temperature,
            thinking, reasoningEffort);
    // Thinking mode rejects named and `required` tool choices, so the JSON output mode is used instead
    // of forcing the `getResults` tool call.
    boolean useJsonOutput = thinking == THINKING_ENABLED;
    decimal? requestTemperature = request?.temperature;
    if requestTemperature is decimal {
        span.addTemperature(requestTemperature);
    }
    DeepseekChatUserMessage userMessage = {role: ai:USER, content};
    if useJsonOutput {
        DeepseekChatSystemMessage systemMessage = {
            role: ai:SYSTEM,
            content: getJsonOutputInstruction(responseSchema.schema)
        };
        request.messages = [systemMessage, userMessage];
        request.response_format = {'type: JSON_OBJECT};
    } else {
        request.messages = [userMessage];
        request.tools = getGetResultsTool(responseSchema.schema);
        request.tool_choice = getGetResultsToolChoice();
    }
    span.addInputMessages(request.messages.toJson());

    DeepSeekChatCompletionResponse|error response = llmClient->/chat/completions.post(request);
    if response is error {
        ai:Error err = error ai:LlmConnectionError("Error while connecting to the model", response);
        span.close(err);
        return err;
    }

    span.addResponseId(response.id);
    int? inputTokens = response.usage?.prompt_tokens;
    if inputTokens is int {
        span.addInputTokenCount(inputTokens);
    }
    int? outputTokens = response.usage?.completion_tokens;
    if outputTokens is int {
        span.addOutputTokenCount(outputTokens);
    }

    DeepseekChatResponseChoice[]? choices = response.choices;
    if choices is () || choices.length() == 0 {
        ai:Error err = error("No completion choices");
        span.close(err);
        return err;
    }

    DeepseekChatResponseMessage message = choices[0].message;
    string? finishReason = choices[0].finish_reason;
    if finishReason is string {
        span.addFinishReason(finishReason);
    }
    map<json>|ai:Error llmResult = useJsonOutput ? getJsonOutputResult(message, finishReason)
        : getToolCallResult(message, finishReason);
    if llmResult is ai:Error {
        span.close(llmResult);
        return llmResult;
    }

    anydata|error res = parseResponseAsType(llmResult.toJsonString(), expectedResponseTypedesc,
            responseSchema.isOriginallyJsonObject);
    if res is error {
        ai:Error err = error ai:LlmInvalidGenerationError(string `Invalid value returned from the LLM Client, expected: '${
            expectedResponseTypedesc.toBalString()}', found '${res.toBalString()}'`);
        span.close(err);
        return err;
    }

    anydata|error result = res.ensureType(expectedResponseTypedesc);
    if result is error {
        ai:Error err = error ai:LlmInvalidGenerationError(string `Invalid value returned from the LLM Client, expected: '${
            expectedResponseTypedesc.toBalString()}', found '${(typeof response).toBalString()}'`);
        span.close(err);
        return err;
    }

    span.addOutputMessages(result.toJson());
    span.addOutputType(observe:JSON);
    span.close();
    return result;
}

isolated function getJsonOutputResult(DeepseekChatResponseMessage message, string? finishReason)
        returns map<json>|ai:Error {
    // In the JSON output mode, the content may be blank even when the finish reason is `stop`.
    // See https://api-docs.deepseek.com/guides/json_mode
    string? content = message.content;
    if content is () || content.trim() == "" {
        return error ai:LlmInvalidResponseError(finishReason == LENGTH_FINISH_REASON ?
            TOKEN_LIMIT_REACHED_ERROR : BLANK_JSON_OUTPUT_ERROR);
    }
    map<json>|error result = content.fromJsonStringWithType();
    if result is error {
        return error ai:LlmInvalidResponseError(finishReason == LENGTH_FINISH_REASON ?
            TOKEN_LIMIT_REACHED_ERROR : INVALID_JSON_OUTPUT_ERROR, result);
    }
    return result;
}

isolated function getToolCallResult(DeepseekChatResponseMessage message, string? finishReason)
        returns map<json>|ai:Error {
    DeepseekChatResponseToolCall[]? toolCalls = message.tool_calls;
    if toolCalls is () || toolCalls.length() == 0 {
        return error ai:LlmInvalidResponseError(finishReason == LENGTH_FINISH_REASON ?
            TOKEN_LIMIT_REACHED_ERROR : NO_RELEVANT_RESPONSE_FROM_THE_LLM);
    }
    map<json>|error arguments = toolCalls[0].'function.arguments.fromJsonStringWithType();
    if arguments is error {
        return error ai:LlmInvalidResponseError(finishReason == LENGTH_FINISH_REASON ?
            TOKEN_LIMIT_REACHED_ERROR : NO_RELEVANT_RESPONSE_FROM_THE_LLM, arguments);
    }
    return arguments;
}
