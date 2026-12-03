// Command echo is the program the atago specs in e2e/atago drive in a real
// terminal. It reads entries with the prompt until EOF and prints each one as
//
//	entry=[...]
//
// with a line break inside the entry written as "|", so a spec can tell from
// one line of output what Run returned.
//
// Flags pick the options under test:
//
//	-no-continuation   WithoutLineContinuation
//	-multiline         WithMultiline, with WithIsComplete waiting for a ";"
package main

import (
	"context"
	"errors"
	"flag"
	"fmt"
	"os"
	"strings"

	"github.com/nao1215/prompt"
)

func main() {
	if err := run(); err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
}

func run() error {
	noContinuation := flag.Bool("no-continuation", false, "use WithoutLineContinuation")
	multiline := flag.Bool("multiline", false, "use WithMultiline, complete on a trailing \";\"")
	flag.Parse()

	opts := []prompt.Option{prompt.WithoutHistory()}
	if *noContinuation {
		opts = append(opts, prompt.WithoutLineContinuation())
	}
	if *multiline {
		opts = append(opts,
			prompt.WithMultiline(),
			prompt.WithIsComplete(func(in string) bool { return strings.HasSuffix(in, ";") }),
		)
	}

	p, err := prompt.New("> ", opts...)
	if err != nil {
		return err
	}
	defer p.Close()

	for {
		entry, err := p.Run(context.Background())
		if errors.Is(err, prompt.ErrEOF) {
			return nil
		}
		if err != nil {
			return err
		}
		// The prompt has put the terminal back in cooked mode, so "\n" ends
		// the line on every platform.
		fmt.Printf("entry=[%s]\n", strings.ReplaceAll(entry, "\n", "|"))
	}
}
