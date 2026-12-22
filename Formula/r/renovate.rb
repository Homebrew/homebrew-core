class Renovate < Formula
  desc "Automated dependency updates. Flexible so you don't need to be"
  homepage "https://github.com/renovatebot/renovate"
  url "https://registry.npmjs.org/renovate/-/renovate-45.44.5.tgz"
  sha256 "a0aac4460f9c25455a28ffe0e57eddc75fa6cce0baceb7be4f720e8888256fdb"
  license "AGPL-3.0-only"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "eb26a6f7466416b78d2a91a916c62cee51f9329820de64c3be3298524bf6ab88"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0d16b2e03d0356dbdb894399814764075a0648903fe4bf8866867a206cdd70ce"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0d16b2e03d0356dbdb894399814764075a0648903fe4bf8866867a206cdd70ce"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0d16b2e03d0356dbdb894399814764075a0648903fe4bf8866867a206cdd70ce"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e43c96b4ea691c2da34777c3e1c634a62fee455129e3bc597a29fc5ebd1bcea4"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "e43c96b4ea691c2da34777c3e1c634a62fee455129e3bc597a29fc5ebd1bcea4"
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
