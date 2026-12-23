class OpenCodeReview < Formula
  desc "AI-powered code review tool with deterministic pipelines and an LLM agent"
  homepage "https://open-codereview.ai"
  url "https://github.com/alibaba/open-code-review/archive/refs/tags/v1.15.1.tar.gz"
  sha256 "90b002a1f3bc3174093da6333dca9d5d5acfcaee3b1cad42946d08bd9f3ad064"
  license "Apache-2.0"
  head "https://github.com/alibaba/open-code-review.git", branch: "main"

  bottle do
    manifest_sha256 "1039be528ef3be799b6e5e29c352c82ea4cedd0ff18a393838a4f4707d592979"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8bc457c4d04495debfb09c496db598208ef551dfb97b1750f343067915716803"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8bc457c4d04495debfb09c496db598208ef551dfb97b1750f343067915716803"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8bc457c4d04495debfb09c496db598208ef551dfb97b1750f343067915716803"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c3b43b37932c37acb5586ae3ec4c5035e76ba394c6f572ba035d606bd59677d9"
    sha256 cellar: :any,                 x86_64_linux:      "5fc77dd373a56e1043ffdcfd0d88026db54fe9094065750525046bda1d6ffbae"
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
