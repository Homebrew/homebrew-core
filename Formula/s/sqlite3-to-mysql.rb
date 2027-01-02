class Sqlite3ToMysql < Formula
  include Language::Python::Virtualenv

  desc "Transfer data from SQLite to MySQL"
  homepage "https://techouse.github.io/sqlite3-to-mysql/"
  url "https://files.pythonhosted.org/packages/49/91/20883ce4156991db5dbcbf3d2e6510c36bac824f9fb0818a01891485ecbf/sqlite3_to_mysql-2.6.2.tar.gz"
  sha256 "307e3824836f49df171b77d2375c0f9a9ee88ffa2904fb8d81f36a430f025063"
  license "MIT"
  head "https://github.com/techouse/sqlite3-to-mysql.git", branch: "master"

  bottle do
    manifest_sha256 "c109962ef662b8bff1198a12c1805f18c56b680e37b5e741dd4cdadf7141b3f4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8cfe63dd941b62438dbaba1fcaa5844802dd4a2a2d22b5877f58dfa774f3d949"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "46bc47dee3d44b1f2e5a66ce313cdd195714916861b1da12b641924a583a33b8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "79cd07445fb57674b32f808e0016ad373dcb408035c05c1e24b16795b6ca66b8"
    sha256 cellar: :any,                 arm64_linux:       "418f06ac495815f72d4c5d3916d5413d35b779c70ed7102a7db961d789edd757"
    sha256 cellar: :any,                 x86_64_linux:      "cb55a577f5fa20dadc560a2e07b5faf1fe582bb0c992c634adfc5a0cc4d2a532"
  end

  depends_on "python@3.15"

  uses_from_macos "sqlite"

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "mysql-connector-python" do
    url "https://files.pythonhosted.org/packages/21/a8/655982dc4208de67801442da33604e0c09ee6997aea27fc1d55a605ba8a0/mysql_connector_python-26.10.0.tar.gz"
    sha256 "cdc02299905b6bc335de396246e751e7c568c8cf61f3abc38c7fec8b0b0c4580"

    # Apply Fedora patch to support OpenSSL 4 / Python 3.15
    # https://src.fedoraproject.org/rpms/mysql-connector-python/blob/rawhide/f/mysql-connector-python-python315-ssl.patch
    patch :p2 do
      file "Patches/mysql-connector-python/mysql-connector-python-python315-ssl.patch"
      type :unofficial
    end
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "python-dateutil" do
    url "https://files.pythonhosted.org/packages/18/39/b3927f3616f6223832f9b760e4208e8a7c7e1dea2b4d9ad7d32a5d214c3a/python_dateutil-4.0.0.tar.gz"
    sha256 "d7295ff14fdc0f92f662100bfb6c551d160ca090f2939f1ec5b9794265c03f06"
  end

  resource "pytimeparse2" do
    url "https://files.pythonhosted.org/packages/19/10/cc63fecd69905eb4d300fe71bd580e4a631483e9f53fdcb8c0ad345ce832/pytimeparse2-1.7.1.tar.gz"
    sha256 "98668cdcba4890e1789e432e8ea0059ccf72402f13f5d52be15bdfaeb3a8b253"
  end

  resource "simplejson" do
    url "https://files.pythonhosted.org/packages/8c/c1/33e537d655a55e983c247cd794378d8206228621f1420f889f4643315adc/simplejson-4.3.0.tar.gz"
    sha256 "ffe34ab51a0d37e6d1c661a5672df00d2d5e18804e38eac07abffb83fa5ec3d7"
  end

  resource "sqlglot" do
    url "https://files.pythonhosted.org/packages/6c/81/f3df947b2da58b47e6e69d6af742d801e6152ab97a599a9ade13320319d7/sqlglot-30.41.0.tar.gz"
    sha256 "82c34854caa8a70e8d7eb0527fed35a093a0625caa88537dee4ef9bee3d82fec"
  end

  resource "tabulate" do
    url "https://files.pythonhosted.org/packages/46/58/8c37dea7bbf769b20d58e7ace7e5edfe65b849442b00ffcdd56be88697c6/tabulate-0.10.0.tar.gz"
    sha256 "e2cfde8f79420f6deeffdeda9aaec3b6bc5abce947655d17ac662b126e48a60d"
  end

  resource "tqdm" do
    url "https://files.pythonhosted.org/packages/68/5d/76f17d96e65e5f163a14e16be5e52e6b86aab549c9fd36a016e731256081/tqdm-4.70.2.tar.gz"
    sha256 "ade66c02b42aad5b97ae4ac56d6a3811e1bba404be081ae325e95d510f39079c"
  end

  resource "tzdata" do
    url "https://files.pythonhosted.org/packages/7a/29/6a1391d31cd00ff9e927215a224a880e1e84e826b64ba80a499e51c074d8/tzdata-2026.6.tar.gz"
    sha256 "85d2cd9c09f81f0bb29db27759fc83af4f1e620efb814f8c5bf8b4cc4feece6d"
  end

  resource "unidecode" do
    url "https://files.pythonhosted.org/packages/94/7d/a8a765761bbc0c836e397a2e48d498305a865b70a8600fd7a942e85dcf63/Unidecode-1.4.0.tar.gz"
    sha256 "ce35985008338b676573023acc382d62c264f307c8f7963733405add37ea2b23"
  end

  allow_network_access! [:build, :test]

  def install
    virtualenv_install_with_resources

    generate_completions_from_executable(bin/"sqlite3mysql", shell_parameter_format: :click)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sqlite3mysql --version")

    dummy_sqlite_file = testpath/"dummy.sqlite"
    system "sqlite3", dummy_sqlite_file, <<~SQL
      CREATE TABLE t(id INTEGER PRIMARY KEY, name TEXT);
      INSERT INTO t VALUES (1, 'alpha'), (2, 'beta');
    SQL

    port = free_port
    output = shell_output("#{bin}/sqlite3mysql --sqlite-file #{dummy_sqlite_file} " \
                          "--mysql-database nonexistent --mysql-user root " \
                          "--mysql-host 127.0.0.1 --mysql-port #{port} 2>&1", 1)
    assert_match "Can't connect to MySQL server", output
  end
end
