class Renovate < Formula
  desc "Automated dependency updates. Flexible so you don't need to be"
  homepage "https://github.com/renovatebot/renovate"
  url "https://registry.npmjs.org/renovate/-/renovate-45.44.0.tgz"
  sha256 "367fb3a7e74f89451137b5ca1adddbc96638420c01362bcae4aa9ba14b691be4"
  license "AGPL-3.0-only"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "f1f36a3cb464a896c1bf93802c8e5c5b786b765227e7808240392d93fc3c62c4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d1ae9606febf4bcb0b0d1850c34c2735f713de5dc486eb62f69d051b586b7f3e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d1ae9606febf4bcb0b0d1850c34c2735f713de5dc486eb62f69d051b586b7f3e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d1ae9606febf4bcb0b0d1850c34c2735f713de5dc486eb62f69d051b586b7f3e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "958ff91127dea922a80e541b0ad2b595b6ddd4f23d3093915ffdc7418c99614c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "958ff91127dea922a80e541b0ad2b595b6ddd4f23d3093915ffdc7418c99614c"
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
