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
    manifest_sha256 "fa13342dd8e18714bd5072168518732eb5ef0f926d38fedecc08f4f2b0f465f8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "37418531d09655d6b1ede3e155c2cb1af89bfa0cdc3a97153bc938fe0ece5689"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "37418531d09655d6b1ede3e155c2cb1af89bfa0cdc3a97153bc938fe0ece5689"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "37418531d09655d6b1ede3e155c2cb1af89bfa0cdc3a97153bc938fe0ece5689"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "541ec05d869f3831097e546ef89cc466aabec1277d74a0d4176a1d8381d86325"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "541ec05d869f3831097e546ef89cc466aabec1277d74a0d4176a1d8381d86325"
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
