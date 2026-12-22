class RbenvChefdk < Formula
  desc "Treat ChefDK as another version in rbenv"
  homepage "https://github.com/docwhat/rbenv-chefdk"
  url "https://github.com/docwhat/rbenv-chefdk/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "79b48257f1a24085a680da18803ba6a94a1dd0cb25bd390629006a5fb67f3b69"
  license "MIT"
  revision 1
  head "https://github.com/docwhat/rbenv-chefdk.git", branch: "main"

  bottle do
    rebuild 1
    manifest_sha256 "303de2bb043dfdd0cff9674e8e7425e7e4897769a7961ce6dada78d79e632bd4"
    sha256 cellar: :any_skip_relocation, all: "dcdf8e0ad350e940be7783e378bf8c146bda6e446a13109511a9d4ed705170c0"
  end

  deprecate! date: "2026-07-17", because: :deprecated_upstream
  disable! date: "2027-01-17", because: :deprecated_upstream

  depends_on "rbenv"

  deny_network_access!

  def install
    prefix.install Dir["*"]
  end

  test do
    assert_match "rbenv-chefdk.bash", shell_output("rbenv hooks exec")
    assert_match "rbenv-chefdk.bash", shell_output("rbenv hooks rehash")
    assert_match "rbenv-chefdk.bash", shell_output("rbenv hooks which")
  end
end
