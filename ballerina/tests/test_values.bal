// Copyright (c) 2025 WSO2 LLC. (http://www.wso2.org).
//
// WSO2 Inc. licenses this file to you under the Apache License,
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

type Blog record {
    string title;
    string content;
};

type Review record {|
    int rating;
    string comment;
|};

const blog1 = {
    // Generated.
    title: "Tips for Growing a Beautiful Garden",
    content: string `Spring is the perfect time to start your garden. 
        Begin by preparing your soil with organic compost and ensure proper drainage. 
        Choose plants suitable for your climate zone, and remember to water them regularly. 
        Don't forget to mulch to retain moisture and prevent weeds.`
};

const blog2 = {
    // Generated.
    title: "Essential Tips for Sports Performance",
    content: string `Success in sports requires dedicated preparation and training.
        Begin by establishing a proper warm-up routine and maintaining good form.
        Choose the right equipment for your sport, and stay consistent with training.
        Don't forget to maintain proper hydration and nutrition for optimal performance.`
};

const review = "{\"rating\": 8, \"comment\": \"Talks about essential aspects of sports performance " +
        "including warm-up, form, equipment, and nutrition.\"}";
const reviewRecord = {
    rating: 8,
    comment: "Talks about essential aspects of sports performance including warm-up, form, equipment, and nutrition."
};

final string expectedPromptStringForRateBlog = string `Rate this blog out of 10.
        Title: ${blog1.title}
        Content: ${blog1.content}`;

final string expectedPromptStringForRateBlog2 = string `Please rate this blog out of 10.
        Title: ${blog2.title}
        Content: ${blog2.content}`;

const expectedPromptStringForRateBlog3 = string `What is 1 + 1?`;

const expectedPromptStringForRateBlog4 = string `Tell me name and the age of the top 10 world class cricketers`;

final string expectedPromptStringForRateBlog5 =
        string `How would you rate this blog content out of 10. Title: ${blog1.title} Content: ${blog1.content} .`;

final string expectedPromptStringForRateBlog6 =
        string `How would you rate this blog out of 10. Title: ${blog1.title} Content: ${blog1.content}`;

final string expectedPromptStringForRateBlog7 =
        string `Please rate this blogs out of 10.
        [{Title: ${blog1.title}, Content: ${blog1.content}}, {Title: ${blog2.title}, Content: ${blog2.content}}]`;

final string expectedPromptStringForRateBlog8 =
    string `How would you rate this text blog out of 10, Title: ${blog1.title} Content: ${blog1.content} .`;

final string expectedPromptStringForRateBlog9 = string
    `How would you rate this text blogs out of 10. Title: ${blog1.title} Content: ${blog1.content} Title: ${blog1.title} Content: ${blog1.content} . Thank you!`;

final string expectedPromptStringForRateBlog10 = string `Evaluate this blogs out of 10.
        Title: ${blog1.title}
        Content: ${blog1.content}

        Title: ${blog1.title}
        Content: ${blog1.content}`;

final string expectedPromptStringForRateBlog11 =
        string `How do you rate this blog content out of 10. Title: ${blog1.title} Content: ${blog1.content} .`;

const expectedPromptStringForBalProgram = string `What's the output of the Ballerina code below?

    ${"```"}ballerina
    import ballerina/io;

    public function main() {
        int x = 10;
        int y = 20;
        io:println(x + y);
    }
    ${"```"}`;

const expectedPromptStringForCountry = string `Which country is known as the pearl of the Indian Ocean?`;

const expectedParameterSchemaStringForRateBlog = {"type": "object", "properties": {"result": {"type": "integer"}}};

const expectedParameterSchemaStringForRateBlog7 = {"type": "object", "properties": {"result": {"type": ["integer", "null"]}}};

const expectedParameterSchemaStringForRateBlog2 = {
    "type": "object",
    "required": ["comment", "rating"],
    "properties": {
        "rating": {"type": "integer", "format": "int64"},
        "comment": {"type": "string"}
    }
};

const expectedParameterSchemaStringForRateBlog3 = {"type": "object", "properties": {"result": {"type": "boolean"}}};

const expectedParameterSchemaStringForRateBlog4 = {
    "type": "object",
    "properties": {
        "result": {
            "type": "array",
            "items": {
                "type": "object",
                "properties": {"name": {"type": "string"}},
                "required": ["name"]
            }
        }
    }
};

const expectedParameterSchemaStringForRateBlog5 = {
    "type": "object",
    "properties": {
        "result": {
            "type": "array",
            "items": {
                "required": ["comment", "rating"],
                "type": "object",
                "properties": {
                    "rating": {"type": "integer", "format": "int64"},
                    "comment": {"type": "string"}
                }
            }
        }
    }
};

const expectedParameterSchemaStringForRateBlog6 = {
    "type": "object",
    "properties": {
        "result": {
            "type": "array",
            "items": {
                "type": "integer"
            }
        }
    }
};

const expectedParamterSchemaStringForBalProgram = {"type": "object", "properties": {"result": {"type": "integer"}}};

const expectedParamterSchemaStringForCountry = {"type": "object", "properties": {"result": {"type": "string"}}};

const expectedParamSchemaForArrayUnionNull = {
    "type": "object",
    "properties": {
        "result": {
            "anyOf": [
                {
                    "type": "array",
                    "items": {
                        "required": [
                            "name"
                        ],
                        "type": "object",
                        "properties": {
                            "name": {
                                "type": "string"
                            }
                        }
                    }
                },
                {
                    "type": "null"
                }
            ]
        }
    }
};

const expectedParameterSchemaForArrayUnionRec = {
    "type": "object",
    "properties": {
        "result": {
            "anyOf": [
                {
                    "type": "array",
                    "items": {
                        "required": [
                            "name"
                        ],
                        "type": "object",
                        "properties": {
                            "name": {
                                "type": "string"
                            }
                        }
                    }
                },
                {
                    "required": [
                        "name"
                    ],
                    "type": "object",
                    "properties": {
                        "name": {
                            "type": "string"
                        }
                    }
                }
            ]
        }
    }
};

const expectedParameterSchemaForArrayUnionBasicType = {
    "type": "object",
    "properties": {
        "result": {
            "anyOf": [
                {
                    "type": "array",
                    "items": {
                        "required": [
                            "name"
                        ],
                        "type": "object",
                        "properties": {
                            "name": {
                                "type": "string"
                            }
                        }
                    }
                },
                {
                    "type": "string"
                }
            ]
        }
    }
};

const expectedParameterSchemaForArrayOnly = {
    "type": "object",
    "properties": {
        "result": {
            "type": "array",
            "items": {
                "required": [
                    "name"
                ],
                "type": "object",
                "properties": {
                    "name": {
                        "type": "string"
                    }
                }
            }
        }
    }
};

const expectedParameterSchemaForRecUnionBasicType = {
    "type": "object",
    "properties": {
        "result": {
            "anyOf": [
                {
                    "required": [
                        "name"
                    ],
                    "type": "object",
                    "properties": {
                        "name": {
                            "type": "string"
                        }
                    }
                },
                {
                    "type": "string"
                }
            ]
        }
    }
};

const expectedParameterSchemaForRecUnionNull = {
    "type": "object",
    "properties": {
        "result": {
            "anyOf": [
                {
                    "required": [
                        "name"
                    ],
                    "type": "object",
                    "properties": {
                        "name": {
                            "type": "string"
                        }
                    }
                },
                {
                    "type": "null"
                }
            ]
        }
    }
};

const expectedContentPartsForTextChunk = string `How would you rate this text chunk content out of 10.` +
    string ` Title: Tips for Growing a Beautiful Garden Content: Spring is the perfect time to start your garden. 
        Begin by preparing your soil with organic compost and ensure proper drainage. 
        Choose plants suitable for your climate zone, and remember to water them regularly. 
        Don't forget to mulch to retain moisture and prevent weeds. .`;

const expectedContentPartsForTextChunkArray = string `How would you rate these text chunks out of 10.` +
    string ` Title: Tips for Growing a Beautiful Garden Content: Spring is the perfect time to start your garden. 
        Begin by preparing your soil with organic compost and ensure proper drainage. 
        Choose plants suitable for your climate zone, and remember to water them regularly. 
        Don't forget to mulch to retain moisture and prevent weeds. Title: Tips for Growing a Beautiful Garden Content: Spring is the perfect time to start your garden. 
        Begin by preparing your soil with organic compost and ensure proper drainage. 
        Choose plants suitable for your climate zone, and remember to water them regularly. 
        Don't forget to mulch to retain moisture and prevent weeds. . Thank you!`;

const JSON_SCHEMA_LABEL = "JSON schema:\n";
const WEATHER_QUERY = "What is the weather and the local time in Colombo?";
const TOOL_CALL_REASONING = "The user wants the weather and the time, so call both tools.";
const WEATHER_ANSWER = "It is sunny in Colombo and the local time is 10.00 AM.";
const WEATHER_ANSWER_REASONING = "Both tools returned, so summarize the results.";
const FORECAST_ANSWER = "Tomorrow will be rainy in Colombo.";
const SESSION_GREETING_PREFIX = "Hello from ";
const LARGE_REASONING_SESSION_PREFIX = "Hello from a large session ";
const SESSION_ANSWER = "OK";
const FOLLOW_UP_QUERY = "What did you think about?";
const TOKEN_LIMIT_QUERY = "Think about this for a very long time.";
const BLANK_JSON_QUERY = "Return blank content.";
const TRUNCATED_JSON_QUERY = "Return truncated content.";
const INVALID_JSON_QUERY = "Return invalid content.";
