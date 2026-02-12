package gemini

import (
	. "github.com/zedmd/yoloapi/internal/constant"
	"github.com/zedmd/yoloapi/internal/interfaces"
	"github.com/zedmd/yoloapi/internal/translator/translator"
)

func init() {
	translator.Register(
		Gemini,
		GeminiCLI,
		ConvertGeminiRequestToGeminiCLI,
		interfaces.TranslateResponse{
			Stream:     ConvertGeminiCliResponseToGemini,
			NonStream:  ConvertGeminiCliResponseToGeminiNonStream,
			TokenCount: GeminiTokenCount,
		},
	)
}
