class Corepack < Formula
  desc "Package acting as bridge between Node projects and their package managers"
  homepage "https://github.com/nodejs/corepack"
  url "https://registry.npmjs.org/corepack/-/corepack-0.37.0.tgz"
  sha256 "6d6d915f2ff791d251248003ba839842735be525adec278f7058755c51f5ef60"
  license "MIT"
  compatibility_version 1

  bottle do
    manifest_sha256 "3cc03e03b33a160da5c0cd7fa085cd534d7162e186ede260eaaf0c4270716ca2"
    sha256 cellar: :any_skip_relocation, all: "cec9aea3eb2227e60b480e540ecbf2b2961a2a92de284aa7cce9ded8244967d0"
  end

  depends_on "node"

  conflicts_with "hadoop", because: "both install `yarn` binaries"
  conflicts_with "pnpm", because: "both install `pnpm` and `pnpx` binaries"
  conflicts_with "yarn", because: "both install `yarn` and `yarnpkg` binaries"

  allow_network_access! :test

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    system bin/"corepack"

    (testpath/"package.json").write('{"name": "test"}')
    system bin/"yarn", "add", "jquery"
    system bin/"yarn", "add", "fsevents", "--build-from-source=true" if OS.mac?

    (testpath/"package.json").delete
    system bin/"pnpm", "init"
    assert_path_exists testpath/"package.json", "package.json must exist"
  end
end
