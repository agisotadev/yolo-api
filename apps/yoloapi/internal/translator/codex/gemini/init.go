package gemini

import (
	. "github.com/zedmd/yoloapi/internal/constant"
	"github.com/zedmd/yoloapi/internal/interfaces"
	"github.com/zedmd/yoloapi/internal/translator/translator"
)

func init() {
	translator.Register(
		Gemini,
		Codex,
		ConvertGeminiRequestToCodex,
		interfaces.TranslateResponse{
			Stream:     ConvertCodexResponseToGemini,
			NonStream:  ConvertCodexResponseToGeminiNonStream,
			TokenCount: GeminiTokenCount,
		},
	)
}
