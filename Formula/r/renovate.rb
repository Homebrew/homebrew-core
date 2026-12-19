class Renovate < Formula
  desc "Automated dependency updates. Flexible so you don't need to be"
  homepage "https://github.com/renovatebot/renovate"
  url "https://registry.npmjs.org/renovate/-/renovate-45.42.0.tgz"
  sha256 "2d8a485d9f1d6f3b88f0ea9d3c6071728d57f77b1258a6a00a508e4ef02ca3bf"
  license "AGPL-3.0-only"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "f7558c656d16fb9b923541c3ad70b27793ef509b95875de10fd22bf95a892116"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f480e56802379561740b5f6223aa87d81b04592ef3c7b8884c364ba646d2feb6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f480e56802379561740b5f6223aa87d81b04592ef3c7b8884c364ba646d2feb6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f480e56802379561740b5f6223aa87d81b04592ef3c7b8884c364ba646d2feb6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b4fdad9aa29ee758e78188d88a4d8cb606b87463f2776fcd330f45dfdaca2cbc"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "b4fdad9aa29ee758e78188d88a4d8cb606b87463f2776fcd330f45dfdaca2cbc"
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
