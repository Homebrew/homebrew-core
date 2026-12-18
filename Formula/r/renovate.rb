class Renovate < Formula
  desc "Automated dependency updates. Flexible so you don't need to be"
  homepage "https://github.com/renovatebot/renovate"
  url "https://registry.npmjs.org/renovate/-/renovate-45.39.1.tgz"
  sha256 "d856954e4a0232afd2a7c05cf8566295c408ec82d71e8c57605911f62bab041f"
  license "AGPL-3.0-only"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "f617aae89287c842574c7094082e4dd9c2033082c0d3e8d9a5aa94201622b81c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b824148436989f4f94ffe7e123149f648b06a880b563b6c5a86bca448600f3b0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b824148436989f4f94ffe7e123149f648b06a880b563b6c5a86bca448600f3b0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b824148436989f4f94ffe7e123149f648b06a880b563b6c5a86bca448600f3b0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "96d654730dfd063a1840c63e64bf80bc3294bc44269255aebffdfe16a084e3ac"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "96d654730dfd063a1840c63e64bf80bc3294bc44269255aebffdfe16a084e3ac"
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
