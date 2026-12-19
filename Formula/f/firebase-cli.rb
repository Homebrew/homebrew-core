class FirebaseCli < Formula
  desc "Firebase command-line tools"
  homepage "https://firebase.google.com/docs/cli/"
  url "https://registry.npmjs.org/firebase-tools/-/firebase-tools-16.0.1.tgz"
  sha256 "016409d9c9ddaa172fee5775c290b83000e3db2082a1ea741e3bef48a91ffdf7"
  license "MIT"

  bottle do
    manifest_sha256 "c1966ed535d29dac1bdee41320586f281763248c3f61a3971cc8d85749834a48"
    sha256 cellar: :any, arm64_golden_gate: "2ffaad2ee20504bb94afec3ad7233334920d2079ad58774ec04fe530265ecc56"
    sha256 cellar: :any, arm64_tahoe:       "2ffaad2ee20504bb94afec3ad7233334920d2079ad58774ec04fe530265ecc56"
    sha256 cellar: :any, arm64_sequoia:     "e4c5daf9d44c27f6c36dc68a5dda3ca326c91edae6762e31653604f65b6364aa"
    sha256 cellar: :any, arm64_linux:       "143d121100285a2617f6490c43aa48deec6722bbc1988ba9224ff318f9bc62a8"
    sha256 cellar: :any, x86_64_linux:      "02dd00c3371e98d10a59e903fa90f132e27bf04e4d1d8bcf86d89a9861683192"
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
