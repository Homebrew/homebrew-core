class Has < Formula
  desc "Checks presence of various command-line tools and their versions on the path"
  homepage "https://github.com/kdabir/has"
  url "https://github.com/kdabir/has/archive/refs/tags/v1.6.0.tar.gz"
  sha256 "99b4b82d8b935521bd1b44bf7a6af3421f4c850a28b8edfee39e6ee75af4d78f"
  license "MIT"
  head "https://github.com/kdabir/has.git", branch: "master"

  bottle do
    manifest_sha256 "a9953873ff932437aeacd58dd672cd1b9aac0267d239b772c853512427887215"
    sha256 cellar: :any_skip_relocation, all: "01b6b5fa1ca423996dc8648cd076389b26fc2d6e3c4c0cf6f1fd8bdf9d161f9c"
  end

  deny_network_access!

  def install
    bin.install "has"
  end

  test do
    assert_match "git", shell_output("#{bin}/has git")
    assert_match version.to_s, shell_output("#{bin}/has --version")
  end
end
