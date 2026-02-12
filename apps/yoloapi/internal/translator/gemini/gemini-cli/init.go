package geminiCLI

import (
	. "github.com/zedmd/yoloapi/internal/constant"
	"github.com/zedmd/yoloapi/internal/interfaces"
	"github.com/zedmd/yoloapi/internal/translator/translator"
)

func init() {
	translator.Register(
		GeminiCLI,
		Gemini,
		ConvertGeminiCLIRequestToGemini,
		interfaces.TranslateResponse{
			Stream:     ConvertGeminiResponseToGeminiCLI,
			NonStream:  ConvertGeminiResponseToGeminiCLINonStream,
			TokenCount: GeminiCLITokenCount,
		},
	)
}
