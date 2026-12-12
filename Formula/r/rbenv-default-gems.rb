class RbenvDefaultGems < Formula
  desc "Auto-installs gems for Ruby installs"
  homepage "https://github.com/rbenv/rbenv-default-gems"
  url "https://github.com/rbenv/rbenv-default-gems/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "8271d58168ab10f0ace285dc4c394e2de8f2d1ccc24032e6ed5924f38dc24822"
  license "MIT"
  revision 1
  head "https://github.com/rbenv/rbenv-default-gems.git", branch: "master"

  bottle do
    rebuild 2
    manifest_sha256 "ee90dd3dc0e9a32c1d50ea69e35659659122d687e68b52214c4deda0a95df2d2"
    sha256 cellar: :any_skip_relocation, all: "ec2121dbae6293c76ef8493c2a22b95f44e2ba23442525daba4757bd9cc3b535"
  end

  depends_on "rbenv"

  # Fix dependency on rbenv's `gem` shim being in the path
  patch do
    url "https://github.com/rbenv/rbenv-default-gems/commit/ead67889c91c53ad967f85f5a89d986fdb98f6fb.patch?full_index=1"
    sha256 "ac6a5654c11d3ef74a97029ed86b8a7b6ae75f4ca7ff4d56df3fb35e7ae0acb8"
    type :backport
    resolves "https://github.com/rbenv/rbenv-default-gems/pull/3"
  end

  deny_network_access!

  def install
    prefix.install Dir["*"]
  end

  test do
    assert_match "default-gems.bash", shell_output("rbenv hooks install")
  end
end
