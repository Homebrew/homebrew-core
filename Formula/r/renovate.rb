class Renovate < Formula
  desc "Automated dependency updates. Flexible so you don't need to be"
  homepage "https://github.com/renovatebot/renovate"
  url "https://registry.npmjs.org/renovate/-/renovate-45.54.4.tgz"
  sha256 "2b073fe50f4b10311c6d09bbd50bcda46aace9f1182a97e9068e0cc35d189f4e"
  license "AGPL-3.0-only"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "ec112e09481095c849083ff96e93e6d22e350bbc2afc55db4061bad0f8d39ca1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e0afbdfddfde8ac5dd200bb921c8b3fc5e0dee79320f9edf93a95c366fecb3e9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e0afbdfddfde8ac5dd200bb921c8b3fc5e0dee79320f9edf93a95c366fecb3e9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e0afbdfddfde8ac5dd200bb921c8b3fc5e0dee79320f9edf93a95c366fecb3e9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "66707cfb3b479b80c60457ddcf3bf05d0fe7c1c18a69ee778c138f09af2c9ecd"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "66707cfb3b479b80c60457ddcf3bf05d0fe7c1c18a69ee778c138f09af2c9ecd"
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
