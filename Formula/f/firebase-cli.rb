class FirebaseCli < Formula
  desc "Firebase command-line tools"
  homepage "https://firebase.google.com/docs/cli/"
  url "https://registry.npmjs.org/firebase-tools/-/firebase-tools-15.40.0.tgz"
  sha256 "6a0aa7041497285336a7a93666a3256ef78cae3ea7e85a14627bf3035be471fa"
  license "MIT"

  bottle do
    manifest_sha256 "776c13216efd07d8408eff3f3c8e4d8a16e0e25ec30d1d473ba3713624ce5718"
    sha256 cellar: :any, arm64_golden_gate: "2a6b321f319abcc46dbaec4bfa23e6fca0862acbcfa50ca180e5e92896434109"
    sha256 cellar: :any, arm64_tahoe:       "2a6b321f319abcc46dbaec4bfa23e6fca0862acbcfa50ca180e5e92896434109"
    sha256 cellar: :any, arm64_sequoia:     "2a6b321f319abcc46dbaec4bfa23e6fca0862acbcfa50ca180e5e92896434109"
    sha256 cellar: :any, arm64_linux:       "2ef6d4bc43ac8d22e2daa07c4ab4145b30be5ff127ddf5c14d7ebc0257cc7a70"
    sha256 cellar: :any, x86_64_linux:      "60de1e166485596626e3c84d5b1932ba24d96b8f7c5d3387667592ba5422b45b"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    node_modules = libexec/"lib/node_modules/firebase-tools/node_modules"

    # Remove incompatible pre-built `bare-*` binaries
    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    node_modules.glob("bare-{buffer,fs,path,os,url}/prebuilds/*")
                .each { |dir| rm_r(dir) if dir.basename.to_s != "#{os}-#{arch}" }
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/firebase --version")

    assert_match "Failed to authenticate", shell_output("#{bin}/firebase projects:list", 1)
  end
end
