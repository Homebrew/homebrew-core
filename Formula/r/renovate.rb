class Renovate < Formula
  desc "Automated dependency updates. Flexible so you don't need to be"
  homepage "https://github.com/renovatebot/renovate"
  url "https://registry.npmjs.org/renovate/-/renovate-45.42.0.tgz"
  sha256 "2d8a485d9f1d6f3b88f0ea9d3c6071728d57f77b1258a6a00a508e4ef02ca3bf"
  license "AGPL-3.0-only"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "60a22491f4e25653ed2cf4af21d9b9f6a13df9fc3a5a36751c30812004805043"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "db3ea90b981e7ab8722353e26087ccc3be8f97fd259bdfd17bd94aab6c1e53f6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "db3ea90b981e7ab8722353e26087ccc3be8f97fd259bdfd17bd94aab6c1e53f6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "db3ea90b981e7ab8722353e26087ccc3be8f97fd259bdfd17bd94aab6c1e53f6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "55f37b1799b8f364e3148aa0209fbe347cb6efdcaad20f9a4a2eabf83b66b1f5"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "55f37b1799b8f364e3148aa0209fbe347cb6efdcaad20f9a4a2eabf83b66b1f5"
  end

  depends_on "node"

  uses_from_macos "git", since: :monterey # needs git >= 2.33.0 (Apple Git-136)

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    # Renovate filters child env vars, so Homebrew's git shim cannot run.
    ENV.remove "PATH", HOMEBREW_SHIMS_PATH/"shared"
    system bin/"renovate", "--platform=local", "--enabled=false"
  end
end
