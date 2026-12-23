class Renovate < Formula
  desc "Automated dependency updates. Flexible so you don't need to be"
  homepage "https://github.com/renovatebot/renovate"
  url "https://registry.npmjs.org/renovate/-/renovate-45.47.4.tgz"
  sha256 "2969257c3ac6aa93e80cc79000d9500c9b7eef511545ca20e7ceb386267df2fe"
  license "AGPL-3.0-only"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "bed6bfd630739ae506c5ba4d14b4c0ec406bd8acdfc4e05716bd6dfbf86b0f02"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dccee86dc0cad7a8ff0bf534ba6a1e431c3ed176db52d9cb43830cae365dfc94"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dccee86dc0cad7a8ff0bf534ba6a1e431c3ed176db52d9cb43830cae365dfc94"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "dccee86dc0cad7a8ff0bf534ba6a1e431c3ed176db52d9cb43830cae365dfc94"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3b16e2f93683fec2232186f1387549d0c58a5ff031f10549fc196818ba2e38ed"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3b16e2f93683fec2232186f1387549d0c58a5ff031f10549fc196818ba2e38ed"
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
