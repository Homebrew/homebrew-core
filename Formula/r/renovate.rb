class Renovate < Formula
  desc "Automated dependency updates. Flexible so you don't need to be"
  homepage "https://github.com/renovatebot/renovate"
  url "https://registry.npmjs.org/renovate/-/renovate-45.24.7.tgz"
  sha256 "de4c25c97a4b44e0535beecc990b9c1314776a85716624a9cbc21e344b30eaef"
  license "AGPL-3.0-only"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "16d08988dc91f1d30d5bac38311766f25605b15b68036b076d5fa9e0374cd530"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7a11d06d869a0f09307cefd06222f1b09927b1ee34dcb4af56c71ad928c721c4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "27f523fdbd87825009f391f026fd915511f9485d1e6f9eafdc34b16d7c326754"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7a11d06d869a0f09307cefd06222f1b09927b1ee34dcb4af56c71ad928c721c4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0d97676b04eb77c311ed1a6db41a21391838405345a090d37d30955791b4469d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "0d97676b04eb77c311ed1a6db41a21391838405345a090d37d30955791b4469d"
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
