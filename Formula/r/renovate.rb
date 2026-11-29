class Renovate < Formula
  desc "Automated dependency updates. Flexible so you don't need to be"
  homepage "https://github.com/renovatebot/renovate"
  url "https://registry.npmjs.org/renovate/-/renovate-45.3.2.tgz"
  sha256 "e52262ae712aa5a864d5519bca506e5d2616ff03b1b1c375d55124f94212ef0f"
  license "AGPL-3.0-only"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "051f42844ec4e4cfe8b5bbad33992aee593040cdaf9c195e3f28dd6b429f8328"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dbae184713f4abdd6357d6b80a97cad9522fbde135e51e49aa42a0d847225545"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dbae184713f4abdd6357d6b80a97cad9522fbde135e51e49aa42a0d847225545"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "dbae184713f4abdd6357d6b80a97cad9522fbde135e51e49aa42a0d847225545"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3b495e8438d3ecf0bde1567b1844820e00430833c069979042a1f9ed6ef5fc5f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3b495e8438d3ecf0bde1567b1844820e00430833c069979042a1f9ed6ef5fc5f"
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
