class OpenCodeReview < Formula
  desc "AI-powered code review tool with deterministic pipelines and an LLM agent"
  homepage "https://open-codereview.ai"
  url "https://github.com/alibaba/open-code-review/archive/refs/tags/v1.14.10.tar.gz"
  sha256 "b4e34c086d0212edf3c9f9f9e00fc7e2552ab3cbdd23d4760b30d0ea752d2482"
  license "Apache-2.0"
  head "https://github.com/alibaba/open-code-review.git", branch: "main"

  bottle do
    manifest_sha256 "2bbb31123fb16061337348298e82610e9d13bf5ad53c36116fa41a93850b66a4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "118f0ba0f80d570bc92646d210da84e793fe4468de278aabbe31a5cacaa7d98d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "118f0ba0f80d570bc92646d210da84e793fe4468de278aabbe31a5cacaa7d98d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "118f0ba0f80d570bc92646d210da84e793fe4468de278aabbe31a5cacaa7d98d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "576a3dd441ca76b999cded94b93d2bb0cc10c089dd5c84b7b66462c7c8a83709"
    sha256 cellar: :any,                 x86_64_linux:      "e24f54cbb5bbb597e2b5a8c4fec765cbde7ab62c1430fbc15f37ba645dde134f"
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
