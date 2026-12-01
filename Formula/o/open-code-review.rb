class OpenCodeReview < Formula
  desc "AI-powered code review tool with deterministic pipelines and an LLM agent"
  homepage "https://open-codereview.ai"
  url "https://github.com/alibaba/open-code-review/archive/refs/tags/v1.14.6.tar.gz"
  sha256 "94f5d9691d71777fddc890328f5162e5d7860ad4e603d730da86b81fd172d426"
  license "Apache-2.0"
  head "https://github.com/alibaba/open-code-review.git", branch: "main"

  bottle do
    manifest_sha256 "499bded4e8294ce5f00c9c58f5b1cffea5797f86ed2c1f1e8eadcc9810a2fcfe"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cd0b8238abaa650565e63ece6e666486f7ae4d702740cafcbf020e69d85bb451"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cd0b8238abaa650565e63ece6e666486f7ae4d702740cafcbf020e69d85bb451"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cd0b8238abaa650565e63ece6e666486f7ae4d702740cafcbf020e69d85bb451"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2ed1e1d79e596618285afcefeda78313bf140cdbc5f6fdb3c6a18e4b6a836607"
    sha256 cellar: :any,                 x86_64_linux:      "b4407e7ec73e1a74a5f79fa3ad5a2f775e696a37bf1ee52e32b2f4dfc31ea4f9"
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
