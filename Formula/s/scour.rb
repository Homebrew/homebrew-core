class Scour < Formula
  include Language::Python::Virtualenv

  desc "SVG file scrubber"
  homepage "https://www.codedread.com/scour/"
  url "https://files.pythonhosted.org/packages/75/19/f519ef8aa2f379935a44212c5744e2b3a46173bf04e0110fb7f4af4028c9/scour-0.38.2.tar.gz"
  sha256 "6881ec26660c130c5ecd996ac6f6b03939dd574198f50773f2508b81a68e0daf"
  license "Apache-2.0"
  revision 1
  version_scheme 1
  head "https://github.com/scour-project/scour.git", branch: "master"

  bottle do
    rebuild 8
    manifest_sha256 "5c9f63eba6c585fae4e340651324bd53c4874921fb08da5f5ed228e83833ffd7"
    sha256 cellar: :any_skip_relocation, all: "ed9276f7f3832a16f8c8a2a6a7ec83ea5819a5489f7eb4fdceed349bb3e7ca8e"
  end

  depends_on "python@3.15"

  resource "six" do
    url "https://files.pythonhosted.org/packages/94/e7/b2c673351809dca68a0e064b6af791aa332cf192da575fd474ed7d6f16a2/six-1.17.0.tar.gz"
    sha256 "ff70335d468e7eb6ec65b95b99d3a2836546063f63acc5171de367e834932a81"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  test do
    system bin/"scour", "-i", test_fixtures("test.svg"), "-o", "scrubbed.svg"
    assert_path_exists testpath/"scrubbed.svg"
  end
end
