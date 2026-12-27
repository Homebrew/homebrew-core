class OpenCodeReview < Formula
  desc "AI-powered code review tool with deterministic pipelines and an LLM agent"
  homepage "https://open-codereview.ai"
  url "https://github.com/alibaba/open-code-review/archive/refs/tags/v1.15.3.tar.gz"
  sha256 "1aa46fc06d1cf75b0d5328d2bd131feb5e0ca06daee0b0a28c95025346bdb70a"
  license "Apache-2.0"
  head "https://github.com/alibaba/open-code-review.git", branch: "main"

  bottle do
    manifest_sha256 "aee21e6524fe45ca31ecab2abb482adbc8b9d4b7a9ec563cc8ed0291628fa4f4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "aac7e198bab8b4e66f2b2281530289c1f9f05677f58db5bc18953922d30e3b27"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "aac7e198bab8b4e66f2b2281530289c1f9f05677f58db5bc18953922d30e3b27"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "aac7e198bab8b4e66f2b2281530289c1f9f05677f58db5bc18953922d30e3b27"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bc5d7df2ca3bb4414e9904700c129fa6e63e5dfae44a505c84a9b01ebe9e1d1a"
    sha256 cellar: :any,                 x86_64_linux:      "c1bfc6f1af1c68df643b3dfbb360c6a515ce569f53a76c5754f2167c0dbeaef1"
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
