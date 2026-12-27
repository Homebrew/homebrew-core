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
    manifest_sha256 "e626b0f3bae986f753a57c28883858734988e79248f38238b6dc2c4789f4c403"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d72f0fc434639015b9acf82907a0c385d3bad7506bf77e9931bcdaef5398220d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d72f0fc434639015b9acf82907a0c385d3bad7506bf77e9931bcdaef5398220d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d72f0fc434639015b9acf82907a0c385d3bad7506bf77e9931bcdaef5398220d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3ea702faea31a0e719fee37d8b57e6b88c27f724b68d366f3748208d16f7de06"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3ea702faea31a0e719fee37d8b57e6b88c27f724b68d366f3748208d16f7de06"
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
