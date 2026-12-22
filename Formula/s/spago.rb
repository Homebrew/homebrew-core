class Spago < Formula
  desc "PureScript package manager and build tool"
  homepage "https://github.com/purescript/spago"
  url "https://registry.npmjs.org/spago/-/spago-1.0.6.tgz"
  sha256 "a570f026a1953419948e8c7b22b0c4de31069fd7e2a4a49e3840ccb641aaa305"
  license "BSD-3-Clause"
  head "https://github.com/purescript/spago.git", branch: "master"

  bottle do
    manifest_sha256 "2babe48565f617a04d594baab921590a52d956247ee7bcb2078816c30410ba01"
    sha256 cellar: :any_skip_relocation, all: "7ac4e8b81a7731ec59286eddb740392773de0d61fccb9cc4a9e0bd1f3a3f53b3"
  end

  depends_on "node"
  depends_on "purescript"

  allow_network_access! [:build, :test]

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    system bin/"spago", "init"
    assert_path_exists testpath/"spago.yaml"
    assert_path_exists testpath/"src/Main.purs"
    system bin/"spago", "build"
    assert_path_exists testpath/"output/Main/index.js"
  end
end
