class Renovate < Formula
  desc "Automated dependency updates. Flexible so you don't need to be"
  homepage "https://github.com/renovatebot/renovate"
  url "https://registry.npmjs.org/renovate/-/renovate-45.32.4.tgz"
  sha256 "4fbeb15501e05dc0cd5ac005d5803bfb2df0b0f5220c56498bec99a86048d371"
  license "AGPL-3.0-only"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "35ff6ef10b56492fb41f015775665851fdc15777b5743be656e79ac7cbf2fa37"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a70704111d356a7b107e4bfd2a11f36360660515f3ccb687a5f3b4cead595bc6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a70704111d356a7b107e4bfd2a11f36360660515f3ccb687a5f3b4cead595bc6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a70704111d356a7b107e4bfd2a11f36360660515f3ccb687a5f3b4cead595bc6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "61118e608d0e4f665eb6174abf851360a90658bc6613d773944c1456f5bae011"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "61118e608d0e4f665eb6174abf851360a90658bc6613d773944c1456f5bae011"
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
