class Renovate < Formula
  desc "Automated dependency updates. Flexible so you don't need to be"
  homepage "https://github.com/renovatebot/renovate"
  url "https://registry.npmjs.org/renovate/-/renovate-45.16.3.tgz"
  sha256 "b0f34b7337eaef0c535744e84770d76b29cce7bf85e673269de75b4caa3d48df"
  license "AGPL-3.0-only"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "50aa5c33f78b74fc20629ec06ab066f53ceba7c05e621ba5386a401d992e3cb8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fc22c280c87e8da366b6408ede3ad57ca5c68c6dc6d892ef2b36ca43cc1e933c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fc22c280c87e8da366b6408ede3ad57ca5c68c6dc6d892ef2b36ca43cc1e933c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fc22c280c87e8da366b6408ede3ad57ca5c68c6dc6d892ef2b36ca43cc1e933c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b1c3dca062b9a6b915dc5d179ed0e8a452c428331d7330be62d3f818498c37f2"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "b1c3dca062b9a6b915dc5d179ed0e8a452c428331d7330be62d3f818498c37f2"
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
