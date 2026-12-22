class OpenCodeReview < Formula
  desc "AI-powered code review tool with deterministic pipelines and an LLM agent"
  homepage "https://open-codereview.ai"
  url "https://github.com/alibaba/open-code-review/archive/refs/tags/v1.14.17.tar.gz"
  sha256 "22935432845658a39e6c85dd93d1f0b8fb38dd9b9af20235fe3f2d1c93653f99"
  license "Apache-2.0"
  head "https://github.com/alibaba/open-code-review.git", branch: "main"

  bottle do
    manifest_sha256 "002fb4fd01a4fc804f80648b931ac4073f3fb207370675c6c9b40472ea015b09"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fcdb86575f1afd88969ecbd0be48260d6de65b1faf219f8358af3fe4772812f2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fcdb86575f1afd88969ecbd0be48260d6de65b1faf219f8358af3fe4772812f2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fcdb86575f1afd88969ecbd0be48260d6de65b1faf219f8358af3fe4772812f2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "97325384c1ed0d58d611ffd59c977f532f2ae983e606d0971417dbcd6560494b"
    sha256 cellar: :any,                 x86_64_linux:      "17174c22d217ea5ecaf837d237c5fa214149457d13c19d8ce5d5dbcc035dc4d8"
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
