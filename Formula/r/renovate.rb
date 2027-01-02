class Renovate < Formula
  desc "Automated dependency updates. Flexible so you don't need to be"
  homepage "https://github.com/renovatebot/renovate"
  url "https://registry.npmjs.org/renovate/-/renovate-45.60.7.tgz"
  sha256 "6cca7baea26a39ca9d39b519220dc2effedaf84c61ffd3cbef1fa3c56fdfbca4"
  license "AGPL-3.0-only"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "6741244ece78d943724f01fe854e561b2832976732baa1d1c76208047d894098"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ae66963c1815e36e939099077a7445adf5871d98cd9e0faf16c79b5ee43d6f26"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ae66963c1815e36e939099077a7445adf5871d98cd9e0faf16c79b5ee43d6f26"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ae66963c1815e36e939099077a7445adf5871d98cd9e0faf16c79b5ee43d6f26"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "afb00f37a8fada5e87a8104097aa4b85aa26eb05f8bd9d69672d53f472a02ccb"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "afb00f37a8fada5e87a8104097aa4b85aa26eb05f8bd9d69672d53f472a02ccb"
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
