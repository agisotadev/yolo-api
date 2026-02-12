package chat_completions

import (
	. "github.com/zedmd/yoloapi/internal/constant"
	"github.com/zedmd/yoloapi/internal/interfaces"
	"github.com/zedmd/yoloapi/internal/translator/translator"
)

func init() {
	translator.Register(
		OpenAI,
		Codex,
		ConvertOpenAIRequestToCodex,
		interfaces.TranslateResponse{
			Stream:    ConvertCodexResponseToOpenAI,
			NonStream: ConvertCodexResponseToOpenAINonStream,
		},
	)
}
