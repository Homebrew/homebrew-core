class OpenCodeReview < Formula
  desc "AI-powered code review tool with deterministic pipelines and an LLM agent"
  homepage "https://open-codereview.ai"
  url "https://github.com/alibaba/open-code-review/archive/refs/tags/v1.15.3.tar.gz"
  sha256 "1aa46fc06d1cf75b0d5328d2bd131feb5e0ca06daee0b0a28c95025346bdb70a"
  license "Apache-2.0"
  head "https://github.com/alibaba/open-code-review.git", branch: "main"

  bottle do
    manifest_sha256 "48fe69988ab254138c3cc3da497244f82234fff10f71c7f51887231855a44f3b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fbfc36047b43bf673c7a414c0f24b806711f4536706cd21faff99bffc18447db"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fbfc36047b43bf673c7a414c0f24b806711f4536706cd21faff99bffc18447db"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fbfc36047b43bf673c7a414c0f24b806711f4536706cd21faff99bffc18447db"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "035cde8c3fc4bb4066d5efc15c85d31cd7c0281c286b811f644d2fcf2977d422"
    sha256 cellar: :any,                 x86_64_linux:      "5aa95838ae5c3b1ecac750e9fc4b0594f3799f5ffc24eca399cfb7782683c002"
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
