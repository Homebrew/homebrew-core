class Papeer < Formula
  desc "Convert websites into eBooks and Markdown"
  homepage "https://papeer.tech"
  url "https://github.com/lapwat/papeer/archive/refs/tags/v0.9.4.tar.gz"
  sha256 "53b660b9d5dc6dfa783a2aa6d83b736a8706706f26b00fc53e7be7aa9f670c81"
  license "GPL-3.0-only"

  bottle do
    manifest_sha256 "2ecde735965ba8bcf7d0c7862870939f71b45e87ee2f30c8db9d524a7d27a9d2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c709aa22b375a43e7482a732f3dd411d9df4541f26427fa4e141bb47d7604728"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c709aa22b375a43e7482a732f3dd411d9df4541f26427fa4e141bb47d7604728"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c709aa22b375a43e7482a732f3dd411d9df4541f26427fa4e141bb47d7604728"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d5299348e9d736e046d73ed093777acbbe95494b743df582db91aabb4183ec03"
    sha256 cellar: :any,                 x86_64_linux:      "ca5ba2190acf076c9a2b78ad0352f968fed105043d81f2819c779698e179edbf"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args

    generate_completions_from_executable(bin/"papeer", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/papeer version")

    output = shell_output("#{bin}/papeer list https://12factor.net/ --selector='section.concrete>article>h2>a'")
    assert_match "8  VIII. Concurrency", output
  end
end
