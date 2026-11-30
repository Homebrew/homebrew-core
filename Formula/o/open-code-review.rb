class OpenCodeReview < Formula
  desc "AI-powered code review tool with deterministic pipelines and an LLM agent"
  homepage "https://open-codereview.ai"
  url "https://github.com/alibaba/open-code-review/archive/refs/tags/v1.14.5.tar.gz"
  sha256 "c22cfbf3651595797456e6d4bda69bde806244ad7c5d17af69398f7e66bc63f5"
  license "Apache-2.0"
  head "https://github.com/alibaba/open-code-review.git", branch: "main"

  bottle do
    manifest_sha256 "65950fa00a20a737cf4f94b79c93396889ae6e36928275b7890cfd53304ba3b1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f98fe7c3747c6c464e93c74a90d6fa3e15d957bc5eee1a5cb8aa529fa6891bfe"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f98fe7c3747c6c464e93c74a90d6fa3e15d957bc5eee1a5cb8aa529fa6891bfe"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f98fe7c3747c6c464e93c74a90d6fa3e15d957bc5eee1a5cb8aa529fa6891bfe"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a774c70601994db6b567cceff6de90e96abde0583b43055054d7fc0b52ad56b7"
    sha256 cellar: :any,                 x86_64_linux:      "bd5cb3d76f04fd81d7c51bd5a6a3af4bbb6bbfd95de95b53df9ae6a9e3e6af4c"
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
