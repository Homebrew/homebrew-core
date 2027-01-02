class ThingsCli < Formula
  include Language::Python::Virtualenv

  desc "Command-line interface for the Things app"
  homepage "https://github.com/thingsapi/things-cli"
  url "https://github.com/thingsapi/things-cli/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "55ede67c97a9ef4a4664105ce5fa5855332f358f52e63fe183c002428bf5e1e0"
  license "Apache-2.0"
  head "https://github.com/thingsapi/things-cli.git", branch: "master"

  depends_on :macos # setup.py requires py2app
  depends_on "python@3.15"

  pypi_packages package_name: "things-cli"

  resource "argcomplete" do
    url "https://files.pythonhosted.org/packages/81/49/ed5eda857def796df933e7f09e44af15f585408f5baa80fe0415197ff751/argcomplete-3.9.3.tar.gz"
    sha256 "4a5c5e3fa695b75c0d8691c9240d9720c076f22590009f34f3ee5695f8bef138"
  end

  resource "things-py" do
    url "https://files.pythonhosted.org/packages/b2/61/be69a754376444f85bfd7ba41d820353fc1ed2759aef4ba3c3177f4757dd/things_py-1.1.0.tar.gz"
    sha256 "74da445f499dc647e01671a3aeebffb2e1b2c032cef98b6704dc21c6acb36d6f"
  end

  def install
    virtualenv_install_with_resources
  end

  test do
    db = testpath/"main.sqlite"
    system libexec/"bin/python", "-c", <<~PYTHON, db
      import plistlib
      import sqlite3
      import sys

      db = sqlite3.connect(sys.argv[1])
      db.executescript("""
        CREATE TABLE Meta (key TEXT, value TEXT);
        CREATE TABLE TMArea (uuid TEXT, title TEXT, "index" INTEGER);
        CREATE TABLE TMAreaTag (areas TEXT, tags TEXT);
        CREATE TABLE TMTag (uuid TEXT, title TEXT, "index" INTEGER);
      """)
      db.execute("INSERT INTO Meta VALUES ('databaseVersion', ?)", (plistlib.dumps(22).decode(),))
      db.execute("INSERT INTO TMArea VALUES ('area-1', 'Home', 0)")
      db.commit()
    PYTHON

    assert_match "Home", shell_output("#{bin}/things-cli --database #{db} areas")
  end
end
