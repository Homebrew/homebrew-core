class Buildifier < Formula
  desc "Format bazel BUILD files with a standard convention"
  homepage "https://github.com/bazelbuild/buildtools"
  url "https://github.com/bazelbuild/buildtools/archive/refs/tags/v10.3.0.tar.gz"
  sha256 "702c430e765721c7936e60904bbd61d66a1830940caefc03b8f0df08281a50f1"
  license "Apache-2.0"
  head "https://github.com/bazelbuild/buildtools.git", branch: "main"

  bottle do
    manifest_sha256 "9eeab05339917aabc4838c37b15db46f4a26657d8df4061f2e2312a9136d9e36"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4b2446ff56c3e7293dbb6d163845377f555122af5f0881a1c407ca157ac8c792"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4b2446ff56c3e7293dbb6d163845377f555122af5f0881a1c407ca157ac8c792"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4b2446ff56c3e7293dbb6d163845377f555122af5f0881a1c407ca157ac8c792"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "941e50b5ce0c25ab355b6d4f22cf823f7ccdf01f759876b89dc5f97843c6595a"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "0e63ad40e922219fa142797bd6c0b8bebf64de031f4d853e9189dffefc69d30b"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./buildifier"
  end

  test do
    touch testpath/"BUILD"
    system bin/"buildifier", "-mode=check", "BUILD"
  end
end
