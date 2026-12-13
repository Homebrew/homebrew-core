class Renovate < Formula
  desc "Automated dependency updates. Flexible so you don't need to be"
  homepage "https://github.com/renovatebot/renovate"
  url "https://registry.npmjs.org/renovate/-/renovate-45.30.9.tgz"
  sha256 "8b889fabd7293d7c1cb4d7a1fb889e2fc6a70d358f866245281de42fbff5fc44"
  license "AGPL-3.0-only"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "7e81d091b18ab4a0be60aa1e3aeff6f9eb83300a070fad3ed6437d1ce2d76ec7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "157a94fd712493054923f29726156a07d115377b7c97aa10b71f96290050fbb0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "157a94fd712493054923f29726156a07d115377b7c97aa10b71f96290050fbb0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "157a94fd712493054923f29726156a07d115377b7c97aa10b71f96290050fbb0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bc1a69237e3b33a41cbe5f473aa85248e551938ddbdaf1e8226571224c28d8f5"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "bc1a69237e3b33a41cbe5f473aa85248e551938ddbdaf1e8226571224c28d8f5"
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
