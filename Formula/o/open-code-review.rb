class OpenCodeReview < Formula
  desc "AI-powered code review tool with deterministic pipelines and an LLM agent"
  homepage "https://open-codereview.ai"
  url "https://github.com/alibaba/open-code-review/archive/refs/tags/v1.15.4.tar.gz"
  sha256 "0a2c3c6803904b735d83a8f65866c303831cb65bff4b806cbda36154a505fb5b"
  license "Apache-2.0"
  head "https://github.com/alibaba/open-code-review.git", branch: "main"

  bottle do
    manifest_sha256 "44fd827621533fbcbe2f8b2bf64b9539bf237bb890c2fc75671fbdc74a9339bf"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "beb2303cc6c39b93550a9d494f445822a44e713fe77db381b7e6f1de3ca09763"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "beb2303cc6c39b93550a9d494f445822a44e713fe77db381b7e6f1de3ca09763"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "beb2303cc6c39b93550a9d494f445822a44e713fe77db381b7e6f1de3ca09763"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ebd3f649d43e653962f97878a3137a7661fccd175699aa57670b8e0fbbf386da"
    sha256 cellar: :any,                 x86_64_linux:      "c67ec9817c0fb4dab5d968a107baff4239def74f4cf407a5c029fd02c41b7749"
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
