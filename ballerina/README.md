## Overview

The `ai.deepseek` module provides a DeepSeek-backed `ModelProvider` implementation for the [`ballerina/ai`](https://central.ballerina.io/ballerina/ai/latest) agent framework. Use it to drive DeepSeek models (DeepSeek-V3, DeepSeek-Coder, and others) from Ballerina AI agents and other `ai`-module abstractions, rather than calling the DeepSeek REST API directly.

### Key Features

- Connect and interact with DeepSeek Large Language Models (LLMs)
- Support for the DeepSeek V4 models (`deepseek-flash` and `deepseek-v4-pro`)
- Control over the thinking mode and the reasoning effort
- Efficient handling of conversational prompts and completions
- Secure communication with API key authentication

## Prerequisites

Before using this module in your Ballerina application, first you must obtain the nessary configuration to engage the LLM.



## Quickstart

To use the `ai.deepseek` module in your Ballerina application, update the `.bal` file as follows:

### Step 1: Import the module

Import the `ai.deepseek;` module.

```ballerina
import ballerinax/ai.deepseek;
```

### Step 2: Intialize the Model Provider

Here's how to initialize the Model Provider:

```ballerina
import ballerina/ai;
import ballerinax/ai.deepseek;

final ai:ModelProvider deepseekModel = check new deepseek:ModelProvider("deepseekApiKey");
```

The provider uses the `deepseek-flash` model in non-thinking mode by default. A different model, the thinking mode and the reasoning effort can be configured as follows:

```ballerina
final ai:ModelProvider deepseekModel = check new deepseek:ModelProvider("deepseekApiKey", deepseek:DEEPSEEK_V4_PRO,
    thinking = deepseek:THINKING_ENABLED, reasoningEffort = deepseek:EFFORT_HIGH);
```

#### Thinking mode

- Thinking is disabled unless it is enabled with `thinking`, or with a `reasoningEffort` other than `EFFORT_NONE`. When both are set, `thinking` takes precedence. The provider always sends the resolved mode to DeepSeek, so it does not depend on the default mode of the model.
- `temperature` has no effect in thinking mode, and it is not sent.
- `maxTokens` includes the reasoning tokens. When it is not set, the model's default limit applies (64K tokens in thinking mode and 8K tokens in non-thinking mode, at the time of writing). If the limit is reached before the model produces an answer, `chat()` and `generate()` return an error.
- In thinking mode, `generate()` uses the DeepSeek JSON output mode instead of forcing a tool call, since thinking mode does not support named tool choices.
- When a request has tools, thinking mode requires the reasoning content of every previous assistant message in the chat history. The provider keeps the reasoning content of its responses in memory, so it is lost on a restart, is not shared across replicas, and can be evicted when the cache is full. When the reasoning content of a previous assistant message is not available, the request is sent in non-thinking mode instead.

> **Note:** The default maximum token limit changed from 512 tokens to the model's default limit.

> **Note:** The `deepseek-chat` and `deepseek-reasoner` models are deprecated, as DeepSeek discontinued these model names on July 24, 2026. Use `deepseek-flash` in place of `deepseek-chat`, and `deepseek-flash` with `thinking` set to `deepseek:THINKING_ENABLED` in place of `deepseek-reasoner`.

### Step 4: Invoke chat completion

```ballerina
ai:ChatMessage[] chatMessages = [{role: "user", content: "hi"}];
ai:ChatAssistantMessage response = check deepseekModel->chat(chatMessages, tools = []);

chatMessages.push(response);
```
