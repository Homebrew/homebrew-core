class Pyrefly < Formula
  desc "Fast type checker and IDE for Python"
  homepage "https://pyrefly.org/"
  url "https://github.com/pyrefly-org/pyrefly/archive/refs/tags/1.5.2.tar.gz"
  sha256 "dd8af0498eff90ae93b50dcb39dd8bf563fcb5b82a0104d84f12a98b19fd5f6b"
  license "MIT"
  head "https://github.com/pyrefly-org/pyrefly.git", branch: "main"

  bottle do
    manifest_sha256 "a07826fb5d33525b5d5078fffc378c3d33a18b89b955429ba9d28f66f32d844d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c104291113d7b5b53678ed46fd659c9d2b8007f2d611cc12d17250a723d768a8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ca5c672f3e67888f42b356dd4494f3f3cfb12a314e5d680d80e37728a8f5ed82"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0c93a98e6134829a1e2238b7268890c1850130c0d9e8d5a628581333e5e18ac9"
    sha256 cellar: :any,                 arm64_linux:       "ff25dd29f465d2dfb08b2de0d37a766e0931739c8a0d13312e25344722c34296"
    sha256 cellar: :any,                 x86_64_linux:      "ea7324eee8d9b070274df8a15c06a6f3cc3381e4f5286abab53fc31f0ed93ca8"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "pyrefly")
  end

  test do
    system bin/"pyrefly", "init"
    (testpath/"test.py").write <<~PYTHON
      def hello(name: str) -> int:
          return f"Hello, {name}!"
    PYTHON

    output = shell_output("#{bin}/pyrefly check #{testpath}/test.py 2>&1", 1)
    assert_match "`str` is not assignable to declared return type `int`", output
  end
end
