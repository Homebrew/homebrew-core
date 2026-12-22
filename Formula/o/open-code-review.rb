class OpenCodeReview < Formula
  desc "AI-powered code review tool with deterministic pipelines and an LLM agent"
  homepage "https://open-codereview.ai"
  url "https://github.com/alibaba/open-code-review/archive/refs/tags/v1.15.0.tar.gz"
  sha256 "37acca3922060a78ff693e495781f0d7135ccfabe086e060c8b30b2ec35746ac"
  license "Apache-2.0"
  head "https://github.com/alibaba/open-code-review.git", branch: "main"

  bottle do
    manifest_sha256 "98a37ec77f382ee3bcbfba0282336b4bfe2252a82c2ce48c2e72645ed67d1591"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c2d033cba265033bf6db6672c0f59ce231ee614734e872d4258969d5bd7b7f09"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c2d033cba265033bf6db6672c0f59ce231ee614734e872d4258969d5bd7b7f09"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c2d033cba265033bf6db6672c0f59ce231ee614734e872d4258969d5bd7b7f09"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c4762c662207084d99ce4f7d935877dda33ae6aeacccda1b3b8118130b31cf09"
    sha256 cellar: :any,                 x86_64_linux:      "78c44af05a9ee12d5c1dd111b7986a8654a8cc570a8f4d323a118e88860fb5af"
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
