class Renovate < Formula
  desc "Automated dependency updates. Flexible so you don't need to be"
  homepage "https://github.com/renovatebot/renovate"
  url "https://registry.npmjs.org/renovate/-/renovate-45.54.2.tgz"
  sha256 "e2fb6e4b0ff0e7b66146351437dae6d6663d559d3d057675841b84725afcd96e"
  license "AGPL-3.0-only"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "5f9c709036f9989175a5e1d64521b4637985fd1738aa3e0dabaaffc97f152b0d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "55440d9d64923a9f5ee75e3432988250ba7bfd954196c8a9ed174dad33c138a2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "55440d9d64923a9f5ee75e3432988250ba7bfd954196c8a9ed174dad33c138a2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "55440d9d64923a9f5ee75e3432988250ba7bfd954196c8a9ed174dad33c138a2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d9d4700a7be7b1a77a8e76a7c825b72839ef35088a39648e43c44703ff99665c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "d9d4700a7be7b1a77a8e76a7c825b72839ef35088a39648e43c44703ff99665c"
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
