class OpenCodeReview < Formula
  desc "AI-powered code review tool with deterministic pipelines and an LLM agent"
  homepage "https://open-codereview.ai"
  url "https://github.com/alibaba/open-code-review/archive/refs/tags/v1.14.12.tar.gz"
  sha256 "a9e071b610d6e3bd5889eb13c9528481f0c10a2c8b01e2f265446eac96468c1a"
  license "Apache-2.0"
  head "https://github.com/alibaba/open-code-review.git", branch: "main"

  bottle do
    manifest_sha256 "330d2d09c7f6d90fd330596c6a784002d4b2038b1ee6b1c9ecd5be6bce47f0db"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8234ae4bc0b8d0098ad7214e8266b2dcf2d984ed1806cc53712b91a556fb1ecd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8234ae4bc0b8d0098ad7214e8266b2dcf2d984ed1806cc53712b91a556fb1ecd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8234ae4bc0b8d0098ad7214e8266b2dcf2d984ed1806cc53712b91a556fb1ecd"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a480122e6533ec08b9dd16f709015fa478f02d28b94dcf69b87661fb6ad498ca"
    sha256 cellar: :any,                 x86_64_linux:      "c1215c0779894559ae598ef03eb73805d57566f660c122bc71ef57831aa023ce"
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
