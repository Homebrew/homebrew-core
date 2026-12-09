class FirebaseCli < Formula
  desc "Firebase command-line tools"
  homepage "https://firebase.google.com/docs/cli/"
  url "https://registry.npmjs.org/firebase-tools/-/firebase-tools-15.38.1.tgz"
  sha256 "d2098c593cdbdd4afcb441b474a6c96a6b6a960830af73c2dff94ef471ec38ac"
  license "MIT"

  bottle do
    manifest_sha256 "4e6b3599a5bcb7a866b47ab6a66376f61024a355e54565cfa98153111a2506ff"
    sha256 cellar: :any, arm64_golden_gate: "eb2c189b0be0d9cba15f9d1d3d89c2651239995fcdddd0c587f79a1acb99bc38"
    sha256 cellar: :any, arm64_tahoe:       "3781899c5b75be13a2245da1735d211e27a4bfce6fa58785e0d0cb7d812dd5d8"
    sha256 cellar: :any, arm64_sequoia:     "eb2c189b0be0d9cba15f9d1d3d89c2651239995fcdddd0c587f79a1acb99bc38"
    sha256 cellar: :any, arm64_linux:       "a68f885a0f5857affa5dc0c28159f605dbf69b7374bc8cfa0023b96209c938ae"
    sha256 cellar: :any, x86_64_linux:      "94f6a0d851b5facca791633c501624a4304d29e6c9104f6e607a934083e60ea7"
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
