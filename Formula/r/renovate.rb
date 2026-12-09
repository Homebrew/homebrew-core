class Renovate < Formula
  desc "Automated dependency updates. Flexible so you don't need to be"
  homepage "https://github.com/renovatebot/renovate"
  url "https://registry.npmjs.org/renovate/-/renovate-45.20.4.tgz"
  sha256 "affcbc09ea458777ae9df8e5b044915c984162456dd330e515afbe72896d48fa"
  license "AGPL-3.0-only"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "e605147b008ad372d0d63a99ce225773c6720e20adff8ff1e23e3d9d1ee9f254"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d7b62b1bfb44e924e54917a92efdce4ebba84d9282c14421ec20da4d4729eda7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d7b62b1bfb44e924e54917a92efdce4ebba84d9282c14421ec20da4d4729eda7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d7b62b1bfb44e924e54917a92efdce4ebba84d9282c14421ec20da4d4729eda7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0a684b9b39df5f4f012ca0f15e896b86caf316abb8be7a502b0db58d06e50cad"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "0a684b9b39df5f4f012ca0f15e896b86caf316abb8be7a502b0db58d06e50cad"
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
