class Deepline < Formula
  desc "CLI for Deepline data enrichment and durable plays"
  homepage "https://code.deepline.com"
  url "https://registry.npmjs.org/deepline/-/deepline-0.4.61.tgz"
  sha256 "1124338c87f615cc447b934cb25b6bbb6c3355d8867011b8820e9b152a697c49"
  license "MIT"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "e1168ebcb96a0dbb4e183f2bf93bb462f493b9043d313957637e61c0956ccffe"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "53bfb8cdf959f6e9addc9e4d6422fb9e622d032adc4d67c0cb92a9b8a799739a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "53bfb8cdf959f6e9addc9e4d6422fb9e622d032adc4d67c0cb92a9b8a799739a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "53bfb8cdf959f6e9addc9e4d6422fb9e622d032adc4d67c0cb92a9b8a799739a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "de682d308ba847b4863741a7bd17f60888a0f94c8f41180e67756e6800c7601b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "0a800bc0092b1a6a3f8dad5444a64c286145c6be98c090e27d7cef7ef03dcb42"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match '"status": "not connected"',
      shell_output("#{bin}/deepline auth status --auth-scope folder --json")
  end
end
