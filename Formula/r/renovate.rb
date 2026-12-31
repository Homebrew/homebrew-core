class Renovate < Formula
  desc "Automated dependency updates. Flexible so you don't need to be"
  homepage "https://github.com/renovatebot/renovate"
  url "https://registry.npmjs.org/renovate/-/renovate-45.60.2.tgz"
  sha256 "851d2c7b1c482be1615cb8ae096e97caa1aadb9249e4cc8468b038b2c39856ba"
  license "AGPL-3.0-only"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "a3cb4289163f598bb43824c17e96420e3d410f5d1c5d06d4e81ada8dfb0a5928"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "06c245177bae93faa58d18ff9815dd7fd2247b41922d90ec2eac618e7845d898"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "06c245177bae93faa58d18ff9815dd7fd2247b41922d90ec2eac618e7845d898"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "06c245177bae93faa58d18ff9815dd7fd2247b41922d90ec2eac618e7845d898"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cd013dbe94ab62370e68101535bc601256f50075a7b5d44efeb8d8ca1dd1b902"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "cd013dbe94ab62370e68101535bc601256f50075a7b5d44efeb8d8ca1dd1b902"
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
