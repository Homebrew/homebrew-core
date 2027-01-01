class Papeer < Formula
  desc "Convert websites into eBooks and Markdown"
  homepage "https://papeer.tech"
  url "https://github.com/lapwat/papeer/archive/refs/tags/v0.9.7.tar.gz"
  sha256 "1887037f563fd64f6724ef36d0e69aed35c0a57315face3778a4a66df6dc13eb"
  license "GPL-3.0-only"

  bottle do
    manifest_sha256 "5c7cbefcb3619d28a9a72a5a1181643160381c99e1c5d1725fee99bd45b511c9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "862219badd25d119346fed9ea4cf92df9f624469e386f4e628c128bda067eaea"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "862219badd25d119346fed9ea4cf92df9f624469e386f4e628c128bda067eaea"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "862219badd25d119346fed9ea4cf92df9f624469e386f4e628c128bda067eaea"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "99b2ce528f974a91acfa3f3821efa73908cb83d81d1ebf8b8d124ee9685297f1"
    sha256 cellar: :any,                 x86_64_linux:      "31a7cda290515e45a9c0d6df6006a02e890be7984336210b7c0cc3045f69c171"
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
