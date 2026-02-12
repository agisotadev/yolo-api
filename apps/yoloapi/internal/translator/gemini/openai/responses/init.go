package responses

import (
	. "github.com/zedmd/yoloapi/internal/constant"
	"github.com/zedmd/yoloapi/internal/interfaces"
	"github.com/zedmd/yoloapi/internal/translator/translator"
)

func init() {
	translator.Register(
		OpenaiResponse,
		Gemini,
		ConvertOpenAIResponsesRequestToGemini,
		interfaces.TranslateResponse{
			Stream:    ConvertGeminiResponseToOpenAIResponses,
			NonStream: ConvertGeminiResponseToOpenAIResponsesNonStream,
		},
	)
}
