class OpenCodeReview < Formula
  desc "AI-powered code review tool with deterministic pipelines and an LLM agent"
  homepage "https://open-codereview.ai"
  url "https://github.com/alibaba/open-code-review/archive/refs/tags/v1.14.16.tar.gz"
  sha256 "ef0d0404d3b0f108a7e4de269389895a983656d47e7093155196fea9ba673d28"
  license "Apache-2.0"
  head "https://github.com/alibaba/open-code-review.git", branch: "main"

  bottle do
    manifest_sha256 "2067442792e93ce80629a29e0c38df6a72dd85d258cedb60c2e67889c7217993"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cc718bcea4cb1fe7dd0b29ea27ddd521cc882a424393559d69b2c3af8376396b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cc718bcea4cb1fe7dd0b29ea27ddd521cc882a424393559d69b2c3af8376396b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cc718bcea4cb1fe7dd0b29ea27ddd521cc882a424393559d69b2c3af8376396b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2d4c7c1b75156511397796a6285326100ffd21cf42ffd2aaa5c87975743db3f7"
    sha256 cellar: :any,                 x86_64_linux:      "441fd8d98fc192e6f9c32229e93ff86bf4a36808ab5c7bd0219c43ae7b6e2a38"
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
