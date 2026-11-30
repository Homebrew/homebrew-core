class D2 < Formula
  desc "Modern diagram scripting language that turns text to diagrams"
  homepage "https://d2lang.com/"
  url "https://github.com/d2lang/d2/archive/refs/tags/v0.10.1.tar.gz"
  sha256 "0d5feef3944d1c84ca974bd9ccca0b71c68fe08372f56b58b3c35b2327108f47"
  license "MPL-2.0"
  head "https://github.com/d2lang/d2.git", branch: "master"

  bottle do
    manifest_sha256 "db9d59d754747a330cf36b12d2d1cd65acf63ceeb2420528c86b0031676df21b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b740ef4cec47972c8dee4feb413e63baac50b1a15b0f8957bebed7c77f71b839"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b740ef4cec47972c8dee4feb413e63baac50b1a15b0f8957bebed7c77f71b839"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b740ef4cec47972c8dee4feb413e63baac50b1a15b0f8957bebed7c77f71b839"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0d2b0efb45437e13ead23f8bcc7362359d39efd973934bc170394edc9e0b31a5"
    sha256 cellar: :any,                 x86_64_linux:      "4a0e359a754fd9c921f6e9f2aa12d7ec4e99e9523845e08bf45bd3fc8e4f3cc7"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/d2lang/d2/lib/version.Version=v#{version}"
    system "go", "build", *std_go_args(ldflags:)
    man1.install "ci/release/template/man/d2.1"
  end

  test do
    test_file = testpath/"test.d2"
    test_file.write <<~EOS
      homebrew-core -> brew: depends
    EOS

    system bin/"d2", "test.d2"
    assert_path_exists testpath/"test.svg"

    assert_match "dagre is a directed graph layout algorithm implemented natively in Go by Dagro",
      shell_output("#{bin}/d2 layout dagre")

    assert_match version.to_s, shell_output("#{bin}/d2 version")
  end
end
