class OpenCodeReview < Formula
  desc "AI-powered code review tool with deterministic pipelines and an LLM agent"
  homepage "https://open-codereview.ai"
  url "https://github.com/alibaba/open-code-review/archive/refs/tags/v1.14.15.tar.gz"
  sha256 "03341621dece97708d44583e141f22399197eb38f7020cf35597864a02ad01d8"
  license "Apache-2.0"
  head "https://github.com/alibaba/open-code-review.git", branch: "main"

  bottle do
    manifest_sha256 "d0412be59a783d6b0bec9d185bb8ce52d66e305c2e5b64d7d16e6c8b421b1f18"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "54dfac0c1807354d20065fda40b2efe2128a0e20a14b1d3bfaf3f2b071b2d47d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "54dfac0c1807354d20065fda40b2efe2128a0e20a14b1d3bfaf3f2b071b2d47d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "54dfac0c1807354d20065fda40b2efe2128a0e20a14b1d3bfaf3f2b071b2d47d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "aec0f26272acbcc3464b072b8a5d1e2f5a896ccccd2ba1329f09749f33a977f2"
    sha256 cellar: :any,                 x86_64_linux:      "6fd456e24caebfdb258bcf2fd3eb35bc90f928e114b7b39f1311903e62a50f7a"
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
