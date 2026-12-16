class Renovate < Formula
  desc "Automated dependency updates. Flexible so you don't need to be"
  homepage "https://github.com/renovatebot/renovate"
  url "https://registry.npmjs.org/renovate/-/renovate-45.35.2.tgz"
  sha256 "a03b4a7c9b5248f026827c3235ed9d2c7262c8fde84c9f2499fe2af80a7b6534"
  license "AGPL-3.0-only"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "091bf0391b1ffaf8ff938175569ad36f2f50fe4f7de1e811032743b66896fea7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "767d04a7545bd9f89e7b7164d134b79cdf02af90f7d1f8847cfa3725265e28ef"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "767d04a7545bd9f89e7b7164d134b79cdf02af90f7d1f8847cfa3725265e28ef"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "767d04a7545bd9f89e7b7164d134b79cdf02af90f7d1f8847cfa3725265e28ef"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d9e7d26c2c5c4fac6da000ef5a74e999e2e7d9896b5600616aa30a9c52f126d6"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "d9e7d26c2c5c4fac6da000ef5a74e999e2e7d9896b5600616aa30a9c52f126d6"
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
