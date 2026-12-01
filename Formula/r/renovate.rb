class Renovate < Formula
  desc "Automated dependency updates. Flexible so you don't need to be"
  homepage "https://github.com/renovatebot/renovate"
  url "https://registry.npmjs.org/renovate/-/renovate-45.5.0.tgz"
  sha256 "183c410d97a87a793f3b6ffb4591acd9e38fa92272774516b7726a61c193d555"
  license "AGPL-3.0-only"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "a322fb573200c8b194b6c0362320944f07eeee8de28ff1a0c1b24a5533695390"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c74500759ae184dd079cc0d150d34fa0a63581afacb4268a049683aad8e1c454"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c74500759ae184dd079cc0d150d34fa0a63581afacb4268a049683aad8e1c454"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c74500759ae184dd079cc0d150d34fa0a63581afacb4268a049683aad8e1c454"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d363cd33aa9a6b63ff21aedf3c74b5e55dcde98070a50ea37115f6e61a09dd3f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "d363cd33aa9a6b63ff21aedf3c74b5e55dcde98070a50ea37115f6e61a09dd3f"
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
