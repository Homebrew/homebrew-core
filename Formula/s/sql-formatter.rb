class SqlFormatter < Formula
  desc "Whitespace formatter for different query languages"
  homepage "https://sql-formatter-org.github.io/sql-formatter/"
  url "https://registry.npmjs.org/sql-formatter/-/sql-formatter-15.10.1.tgz"
  sha256 "5383940473026666d930731d49a8f764257362ccc7890c1a9443b4c4de54daea"
  license "MIT"

  bottle do
    manifest_sha256 "5899717d81a96c48d9020a94cd2ead728d1e56bf42bb98909904be10f848a385"
    sha256 cellar: :any_skip_relocation, all: "5ba81f8ebcd77f1cf062bc8e8f0b37116d8fd1026f5524aeb7e8136719529676"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    ENV["NPM_CONFIG_FORCE"] = "1"
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sql-formatter --version")

    (testpath/"test.sql").write <<~SQL
      SELECT * FROM users WHERE id = 1;
    SQL

    system bin/"sql-formatter", "--fix", "test.sql"
    expected_output = <<~SQL
      SELECT
        *
      FROM
        users
      WHERE
        id = 1;
    SQL

    assert_equal expected_output, (testpath/"test.sql").read
  end
end
