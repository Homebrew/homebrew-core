class Pgslice < Formula
  desc "Postgres partitioning as easy as pie"
  homepage "https://github.com/ankane/pgslice"
  url "https://github.com/ankane/pgslice/archive/refs/tags/v0.7.2.tar.gz"
  sha256 "8c028497e33be976c7431fbd7d4f5b2318422ffd99625f7aa5c8dcf664179d51"
  license "MIT"
  revision 1

  bottle do
    manifest_sha256 "e5ef988945b1568db4a1a79dc126f50a5fe43769fed723a0287b1d5ffabcdd93"
    sha256 cellar: :any, arm64_golden_gate: "e5d2926615db7584b6839da22e7d84b5419d60f2fdfeccb93eb7032ff25aeb20"
    sha256 cellar: :any, arm64_tahoe:       "3518de9f6d3d1d62c4d82717103ee2e812552fce55eb2b875500e980e6214562"
    sha256 cellar: :any, arm64_sequoia:     "abb3f7a81faa957d49dd9077ace34d0eef3b1229eb53bf6018974985c01e6254"
    sha256 cellar: :any, arm64_linux:       "841c0f484d3c7f534b16b34891e3f7fa6d04a7d15426192d5e9a356112295db9"
    sha256 cellar: :any, x86_64_linux:      "be345cad42e55e2d8d08f6a9d1ff448032c78507f3533bb8b7a70f9781df66c9"
  end

  depends_on "postgresql@19" => :test
  depends_on "libpq"
  depends_on "ruby"

  # List with `gem install --explain pgslice -v #{version}`
  # https://rubygems.org/gems/pgslice/versions/#{version}/dependencies

  resource "thor" do
    url "https://rubygems.org/gems/thor-1.4.0.gem"
    sha256 "8763e822ccb0f1d7bee88cde131b19a65606657b847cc7b7b4b82e772bcd8a3d"
  end

  resource "pg" do
    url "https://rubygems.org/gems/pg-1.6.3.gem"
    sha256 "1388d0563e13d2758c1089e35e973a3249e955c659592d10e5b77c468f628a99"
  end

  resource "cgi" do
    url "https://rubygems.org/gems/cgi-0.5.1.gem"
    sha256 "e93fcafc69b8a934fe1e6146121fa35430efa8b4a4047c4893764067036f18e9"
  end

  allow_network_access! :test

  def install
    ENV["GEM_HOME"] = libexec
    ENV["PG_CONFIG"] = formula_opt_bin("libpq")/"pg_config"

    resources.each do |r|
      system "gem", "install", r.cached_download, "--ignore-dependencies",
             "--no-document", "--install-dir", libexec
    end

    system "gem", "build", "pgslice.gemspec"
    system "gem", "install", "--ignore-dependencies", "pgslice-#{version}.gem"

    bin.install libexec/"bin/pgslice"
    bin.env_script_all_files(libexec/"bin", GEM_HOME: ENV["GEM_HOME"])
  end

  test do
    ENV["LC_ALL"] = "C"
    ENV["PGDATA"] = testpath/"test"

    pg_ctl = formula_opt_bin("postgresql@19")/"pg_ctl"
    port = free_port

    system pg_ctl, "initdb", "--options=-c port=#{port}"
    system pg_ctl, "start", "--log=#{testpath}/log"

    with_env(PGSLICE_URL: "postgres://localhost:#{port}/postgres") do
      output = shell_output("#{bin}/pgslice prep users created_at day 2>&1", 1)
      assert_match "Table not found", output
    ensure
      system pg_ctl, "stop"
    end
  end
end
