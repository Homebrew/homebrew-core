class OpenCodeReview < Formula
  desc "AI-powered code review tool with deterministic pipelines and an LLM agent"
  homepage "https://open-codereview.ai"
  url "https://github.com/alibaba/open-code-review/archive/refs/tags/v1.14.12.tar.gz"
  sha256 "a9e071b610d6e3bd5889eb13c9528481f0c10a2c8b01e2f265446eac96468c1a"
  license "Apache-2.0"
  head "https://github.com/alibaba/open-code-review.git", branch: "main"

  bottle do
    manifest_sha256 "6622d69e1dac0ebea6a368afd10fc94dc9bbe4e6f52d33138225f1dd68afd364"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a73e917de954c9e53b61d7b5c7fa5d0e826b9670f57ca1a786575162a79b9af6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a73e917de954c9e53b61d7b5c7fa5d0e826b9670f57ca1a786575162a79b9af6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a73e917de954c9e53b61d7b5c7fa5d0e826b9670f57ca1a786575162a79b9af6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e44981a9d41b07a8e0679577b431052f1bb689d7b3a88a8e66868c73f98195b3"
    sha256 cellar: :any,                 x86_64_linux:      "9bb606756e7bf7cd18dc33c452957c43103d764d51266550c1157c1bec293b1d"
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
