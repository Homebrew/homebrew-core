class Renovate < Formula
  desc "Automated dependency updates. Flexible so you don't need to be"
  homepage "https://github.com/renovatebot/renovate"
  url "https://registry.npmjs.org/renovate/-/renovate-45.30.1.tgz"
  sha256 "066cc3e330b8cf87a917abdb40b21f3efd5035008b82a1d2c7e9485b272b9b75"
  license "AGPL-3.0-only"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "f5d62787d5b6ab048a1a0d447cb1ce79adfac4739ae0f45846808dbda5135895"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0ad7e3e7c6e736c18fb0e202a84298d2542e8a618303654096bb5586c41cf2a0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0ad7e3e7c6e736c18fb0e202a84298d2542e8a618303654096bb5586c41cf2a0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0ad7e3e7c6e736c18fb0e202a84298d2542e8a618303654096bb5586c41cf2a0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7be6f2718c38210a77055e99a4f224ff21485e3bd606534bb3f750502b542c48"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "7be6f2718c38210a77055e99a4f224ff21485e3bd606534bb3f750502b542c48"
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
