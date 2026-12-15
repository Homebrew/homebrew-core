class OpenCodeReview < Formula
  desc "AI-powered code review tool with deterministic pipelines and an LLM agent"
  homepage "https://open-codereview.ai"
  url "https://github.com/alibaba/open-code-review/archive/refs/tags/v1.14.14.tar.gz"
  sha256 "a5f79e6be2ab358fa2b5412d3c41f4afcfaa713b990b4ed33ef23d7e0f9d684a"
  license "Apache-2.0"
  head "https://github.com/alibaba/open-code-review.git", branch: "main"

  bottle do
    manifest_sha256 "d4f9ce0b04640b8de82b1f1122b376d6173bb50ddcd36a29d3feb09dcb034f85"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d7647cc8ba037669484d65ff99ec14d6465f935860e514f5c480d2b59225d19b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d7647cc8ba037669484d65ff99ec14d6465f935860e514f5c480d2b59225d19b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d7647cc8ba037669484d65ff99ec14d6465f935860e514f5c480d2b59225d19b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2cc3d95cb3614d56ca4fef5ef71f3b4641521ec5b96110b0e08b06c74e7eb97e"
    sha256 cellar: :any,                 x86_64_linux:      "a983932fa52c87bf581874e7bc6806e3425cf205a0a959b8a4334a96fd0d0429"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:, output: bin/"ocr"), "./cmd/opencodereview"
    generate_completions_from_executable(bin/"ocr", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ocr --version")

    # "rules check" resolves which built-in review rule applies to a file.
    # It runs fully offline but expects to sit inside a git repo.
    system "git", "init", testpath
    (testpath/"main.go").write "package main\n"
    output = shell_output("#{bin}/ocr rules check main.go")
    assert_match "File: main.go", output
    assert_match "Pattern: **/*.go", output
    assert_match "Source: System built-in", output
  end
end
