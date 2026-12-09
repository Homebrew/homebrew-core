class Renovate < Formula
  desc "Automated dependency updates. Flexible so you don't need to be"
  homepage "https://github.com/renovatebot/renovate"
  url "https://registry.npmjs.org/renovate/-/renovate-45.20.5.tgz"
  sha256 "d0f019eb10567d75c5648353d6c2e9a357997c95aacf2d862127dc1964553d7a"
  license "AGPL-3.0-only"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "fcf1f6d39063d12cb2aad3c1125eca07f70416194e5f500197489f7c36c51307"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "08ef33555e6ccb40fa144d2d83576b6a3289793afb93c2f8b1fb794193efc2d9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "08ef33555e6ccb40fa144d2d83576b6a3289793afb93c2f8b1fb794193efc2d9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "08ef33555e6ccb40fa144d2d83576b6a3289793afb93c2f8b1fb794193efc2d9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "87edbb609fb29f62e9501852592156892b3078d136bfb7cf0dfda9e0199d4512"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "87edbb609fb29f62e9501852592156892b3078d136bfb7cf0dfda9e0199d4512"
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
