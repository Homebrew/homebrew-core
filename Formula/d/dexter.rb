class Dexter < Formula
  desc "Automatic indexer for Postgres"
  homepage "https://github.com/ankane/dexter"
  url "https://github.com/ankane/dexter/archive/refs/tags/v0.6.3.tar.gz"
  sha256 "5aca9fcb671170bda6ae8a9b6d563a4813237412a658f614bb48c8caf6067f78"
  license "MIT"
  revision 2

  bottle do
    manifest_sha256 "bb3451602c62cf36eb76c7a765e31cf04d9bca80888b73ad4373bba55620a77f"
    sha256 cellar: :any, arm64_golden_gate: "9bb9a60041654ea1ef0829ba801d5cced308c2a453ad6d4773e1a5c345401423"
    sha256 cellar: :any, arm64_tahoe:       "af1c43ccf5fd70b4dabf6737aa476611b795bfb81d4ade01dc10dc26c5c4e2ad"
    sha256 cellar: :any, arm64_sequoia:     "df445025b4cbaaf570719faa38a1c3769847b34740d665c9887c5a9efda15e1e"
    sha256 cellar: :any, arm64_linux:       "51cfc62cde7e7a2b890dbc527a982807bfcdf0fa5f8a8d76417487562dde25c5"
    sha256 cellar: :any, x86_64_linux:      "57ca9326eed4358af70aa0ffe1f0c6f645ff7d51d97368be01796148121e4a9f"
  end

  depends_on "postgresql@19" => :test
  depends_on "libpq"
  depends_on "ruby"

  conflicts_with "dexter-lsp", because: "both install `dexter` binaries"

  resource "google-protobuf" do
    url "https://rubygems.org/gems/google-protobuf-4.33.0.gem"
    sha256 "a4918b45bea5889c38fb82da83a5175209600f9c17fb1698be30d635696b3526"
  end

  resource "pg" do
    url "https://rubygems.org/gems/pg-1.6.2.gem"
    sha256 "58614afd405cc9c2c9e15bffe8432e0d6cfc58b722344ad4a47c73a85189c875"
  end

  resource "pg_query" do
    url "https://rubygems.org/gems/pg_query-6.1.0.gem"
    sha256 "8b005229e209f12c5887c34c60d0eb2a241953b9475b53a9840d24578532481e"
  end

  resource "slop" do
    url "https://rubygems.org/gems/slop-4.10.1.gem"
    sha256 "844322b5ffcf17ed4815fdb173b04a20dd82b4fd93e3744c88c8fafea696d9c7"
  end

  allow_network_access! :test

  def install
    ENV["GEM_HOME"] = libexec
    ENV["PG_CONFIG"] = formula_opt_bin("libpq")/"pg_config"

    resources.each do |r|
      system "gem", "install", r.cached_download, "--ignore-dependencies",
             "--no-document", "--install-dir", libexec
    end

    system "gem", "build", "pgdexter.gemspec"
    system "gem", "install", "--ignore-dependencies", "pgdexter-#{version}.gem"

    bin.install libexec/"bin/dexter"
    bin.env_script_all_files(libexec/"bin", GEM_HOME: ENV["GEM_HOME"])
  end

  test do
    ENV["LC_ALL"] = "C"
    ENV["PGDATA"] = testpath/"test"

    pg_ctl = formula_opt_bin("postgresql@19")/"pg_ctl"
    port = free_port

    system pg_ctl, "initdb", "--options=-c port=#{port} -c unix_socket_directories=#{testpath}"
    system pg_ctl, "start", "--log=#{testpath}/log"
    begin
      output = shell_output("#{bin}/dexter -h #{testpath} -d postgres -p #{port} -s SELECT 1 2>&1", 1)
      assert_match "Install HypoPG", output
    ensure
      system pg_ctl, "stop"
    end
  end
end
