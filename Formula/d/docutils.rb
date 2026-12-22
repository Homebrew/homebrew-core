class Docutils < Formula
  include Language::Python::Virtualenv

  desc "Text processing system for reStructuredText"
  homepage "https://docutils.sourceforge.io"
  url "https://files.pythonhosted.org/packages/7b/23/ea3a45c92502f5ce03735e02bbd9ce2f140817a0768f728cfa7307f7acc5/docutils-0.23.2.tar.gz"
  sha256 "fec9e0c783ddf63dd47727924e28382f5ba2ceae089eb68f150781cd8c4a8bee"
  license all_of: [:public_domain, "BSD-2-Clause", "GPL-3.0-or-later", "Python-2.0"]
  compatibility_version 1

  bottle do
    manifest_sha256 "3c0674f806b4c836922cbc73a9b50121e4db397855b228b4716afdbd1784afa7"
    sha256 cellar: :any_skip_relocation, all: "f52a6ce0dad7175724f9e92943b0cbabc06f856fd21398b9e62f7475f4d9ac59"
  end

  depends_on "python@3.15"

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
    bin.glob("*.py") do |f|
      bin.install_symlink f => f.basename(".py")
    end
  end

  test do
    (testpath/"README.txt").write <<~EOS
      .. include:: docs/header0.txt

      =========================
      README: Docutils
      =========================

      :Author: David Goodger
      :Contact: goodger@python.org
      :Date: $Date: 2023-05-09 20:32:19 +0200 (Di, 09. Mai 2023) $
      :Web site: https://docutils.sourceforge.io/
      :Copyright: This document has been placed in the public domain.

      .. contents::
    EOS

    mkdir_p testpath/"docs"
    touch testpath/"docs/header0.txt"
    system bin/"rst2man", testpath/"README.txt"
  end
end
