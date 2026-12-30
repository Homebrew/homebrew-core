class Repomix < Formula
  desc "Pack repository contents into a single AI-friendly file"
  homepage "https://repomix.com"
  url "https://registry.npmjs.org/repomix/-/repomix-1.20.0.tgz"
  sha256 "9785195b069db16c3783b7ad9f44d968c0897573bf6abdd9e3d158ca1a8dcf33"
  license "MIT"

  bottle do
    manifest_sha256 "f59602356438b6e384494ff5ae47045ffa344b6620b923864c07293572f4e350"
    sha256 cellar: :any_skip_relocation, all: "7ca6fe1bbdd77d704546f9095fb061f35a1902e2633f28e28a245702ecaa5d94"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/repomix --version")

    (testpath/"test_repo").mkdir
    (testpath/"test_repo/test_file.txt").write("Test content")

    output = shell_output("#{bin}/repomix --style plain --compress #{testpath}/test_repo")
    assert_match "Packing completed successfully!", output
    assert_match "This file is a merged representation of the entire codebase", (testpath/"repomix-output.txt").read
  end
end
