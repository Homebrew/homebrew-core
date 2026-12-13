class FirebaseCli < Formula
  desc "Firebase command-line tools"
  homepage "https://firebase.google.com/docs/cli/"
  url "https://registry.npmjs.org/firebase-tools/-/firebase-tools-15.39.0.tgz"
  sha256 "37151e3aa2883d74b413c217c2a170b0b8149bd4e586caadcdd9d1fefe275249"
  license "MIT"

  bottle do
    manifest_sha256 "3392401b8037a8f5bc250aacbf21e4067e59660c71c1760fdad20794edf8381b"
    sha256 cellar: :any, arm64_golden_gate: "94e91df3bacea3bf53725b44800ebb9a838185a314e67524e88b6ca69b93b659"
    sha256 cellar: :any, arm64_tahoe:       "2aceab48e9e3fe2525e26e1f9b1c920737f7910d1da18401bbd67197d8c34490"
    sha256 cellar: :any, arm64_sequoia:     "94e91df3bacea3bf53725b44800ebb9a838185a314e67524e88b6ca69b93b659"
    sha256 cellar: :any, arm64_linux:       "b97e5341b62f856f6ca65ea7998bffb36cfd505b1541b0056e12a0afdbcad78c"
    sha256 cellar: :any, x86_64_linux:      "320903cf231a9e2d7f0d871798d1f9e282aa688e7101d188f4960d63744fea00"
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
