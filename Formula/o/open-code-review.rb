class OpenCodeReview < Formula
  desc "AI-powered code review tool with deterministic pipelines and an LLM agent"
  homepage "https://open-codereview.ai"
  url "https://github.com/alibaba/open-code-review/archive/refs/tags/v1.15.7.tar.gz"
  sha256 "f71cc3c2691fe8dd976ce8e7ccce07483bf7e294276c605d0124817a56a2045b"
  license "Apache-2.0"
  head "https://github.com/alibaba/open-code-review.git", branch: "main"

  bottle do
    manifest_sha256 "b7c4d0d3551715190b2b722d26addd18a23496168b74fe898613bb6594d1dc41"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "494459ecccaa336254aae8851bfce1bfd4b0227366b2cbde157e522322366a6f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "494459ecccaa336254aae8851bfce1bfd4b0227366b2cbde157e522322366a6f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "494459ecccaa336254aae8851bfce1bfd4b0227366b2cbde157e522322366a6f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f9c9e2189c7ab7874fc2ca837b1d14e188ed5cfc6cd127484c14351cbdd5f33d"
    sha256 cellar: :any,                 x86_64_linux:      "7486abee34fd1a62a7641d1ac7dc6d5596fc949e4b1d4f500e4b965db58c43ac"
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
