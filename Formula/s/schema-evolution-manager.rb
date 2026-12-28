class SchemaEvolutionManager < Formula
  desc "Manage postgresql database schema migrations"
  homepage "https://github.com/mbryzek/schema-evolution-manager"
  url "https://github.com/mbryzek/schema-evolution-manager/archive/refs/tags/0.10.18.tar.gz"
  sha256 "d677bd198e6f70423acb276ae994daa180c5ab922c34725b48e650401315546d"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "3fb926957fc736e4ba9e1e06c73ba014c0a7d518eb52b1759d221ffd7f13da53"
    sha256 cellar: :any_skip_relocation, all: "aa5bef1a178f5ae9ceae3131f8e92d5b7d3fc093fd1a83771864996a18dd9450"
  end

  deprecate! date: "2026-12-22", because: :repo_archived
  disable! date: "2027-12-22", because: :repo_archived

  uses_from_macos "ruby"

  deny_network_access!

  def install
    system "./install.sh", prefix
  end

  test do
    (testpath/"new.sql").write <<~SQL
      CREATE TABLE IF NOT EXISTS test (id text);
    SQL
    system "git", "init", "."
    assert_match "File staged in git", shell_output("#{bin}/sem-add ./new.sql")
  end
end
