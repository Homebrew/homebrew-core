class Ovsx < Formula
  desc "Command-line interface for Eclipse Open VSX"
  homepage "https://www.npmjs.com/package/ovsx"
  url "https://registry.npmjs.org/ovsx/-/ovsx-1.5.0.tgz"
  sha256 "497bff2acc58b430660b95d7bd0d6c545fff76d0c71f488921f88c5d0e786860"
  license "EPL-2.0"

  bottle do
    manifest_sha256 "5aec048e3dcc0b12067d5777e5340ca9901e086cf28a6617bdb1fbcbd73391a9"
    sha256 cellar: :any, arm64_golden_gate: "4dd6eab1efb1d6d06d191afa8c6184c280d8fdbaed55401119d7b3ae630c9098"
    sha256 cellar: :any, arm64_tahoe:       "4dd6eab1efb1d6d06d191afa8c6184c280d8fdbaed55401119d7b3ae630c9098"
    sha256 cellar: :any, arm64_sequoia:     "4dd6eab1efb1d6d06d191afa8c6184c280d8fdbaed55401119d7b3ae630c9098"
    sha256 cellar: :any, arm64_linux:       "e4771e895cf8280cc67917b7f7ef5caf98f1b42705378fc35e86609b7aa2640c"
    sha256 cellar: :any, x86_64_linux:      "e77eea430eb429de73f2147deef0140bc9b4776e6c01342335815239183ebea1"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    error = shell_output("#{bin}/ovsx verify-pat 2>&1", 1)
    assert_match "Unable to read the namespace's name", error
  end
end
