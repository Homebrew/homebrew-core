class OpenCodeReview < Formula
  desc "AI-powered code review tool with deterministic pipelines and an LLM agent"
  homepage "https://open-codereview.ai"
  url "https://github.com/alibaba/open-code-review/archive/refs/tags/v1.14.11.tar.gz"
  sha256 "005f0e772db3460d53c0c05148db9b4b7657457173d291432386bdc2ff428bc5"
  license "Apache-2.0"
  head "https://github.com/alibaba/open-code-review.git", branch: "main"

  bottle do
    manifest_sha256 "0f4a3950b8fff27fdb3bee0754852294a0226d4985fb8445b25acb76a3853dd3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8f620b47fa8bc5e9fa33917a056aefca8352b7931994b94cabbd9b8d3023273f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8f620b47fa8bc5e9fa33917a056aefca8352b7931994b94cabbd9b8d3023273f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8f620b47fa8bc5e9fa33917a056aefca8352b7931994b94cabbd9b8d3023273f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a8c64dc4f6ff70f342546579e82bfb1e1308d9562a5f12a3fb141557fbc06470"
    sha256 cellar: :any,                 x86_64_linux:      "591ab5584cab95b68985720b997ed355baffd82cae26de677d6161fd586086c3"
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
