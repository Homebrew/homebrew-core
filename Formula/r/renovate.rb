class Renovate < Formula
  desc "Automated dependency updates. Flexible so you don't need to be"
  homepage "https://github.com/renovatebot/renovate"
  url "https://registry.npmjs.org/renovate/-/renovate-45.17.1.tgz"
  sha256 "f9ac71168d6cdf980688be5b51fb2df4a612e854fcd8ed4e110a87e029883ced"
  license "AGPL-3.0-only"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "ad40e62937a8d51beac5880f085e95a7b42f43a45cbc9f56398484167296e80d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bca8b084e5b4ed6fe544aea623c0e2f82ba103473c3fe87d6f6e19220dd1d32d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bca8b084e5b4ed6fe544aea623c0e2f82ba103473c3fe87d6f6e19220dd1d32d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bca8b084e5b4ed6fe544aea623c0e2f82ba103473c3fe87d6f6e19220dd1d32d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4c98da5c618926771f121972179731eff4eee0d9838652a7f2dc2dd8cc2a5d66"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "4c98da5c618926771f121972179731eff4eee0d9838652a7f2dc2dd8cc2a5d66"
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
