class Postgraphile < Formula
  desc "GraphQL schema created by reflection over a PostgreSQL schema"
  homepage "https://www.graphile.org/postgraphile/"
  url "https://registry.npmjs.org/postgraphile/-/postgraphile-5.3.0.tgz"
  sha256 "6c97c9105123f1f5c983bb86539609a16d08fd518e61274859d98b4c4f92416c"
  license "MIT"

  bottle do
    manifest_sha256 "33f8a8daa5d337bf7bcd0c97314b28d49952ffc859a6b88cc2824f1a2495649b"
    sha256 cellar: :any_skip_relocation, all: "dd0b66d2dcd9a9b98515ec5e6dfa840fd62f2740bb1804ad342e798f257af694"
  end

  depends_on "postgresql@19" => :test
  depends_on "node"

  allow_network_access! [:build, :test]

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    ENV["LC_ALL"] = "C"
    ENV["GRAPHILE_ENV"] = "development"
    ENV["PGDATA"] = testpath/"test"
    ENV["PGHOST"] = testpath.to_s
    ENV["PGPORT"] = free_port.to_s
    pg_bin = dep("postgresql").opt_bin
    pg_ctl = pg_bin/"pg_ctl"

    assert_match version.to_s, shell_output("#{bin}/postgraphile --version")

    system pg_ctl, "initdb", "--options=-c unix_socket_directories=#{testpath}"
    system pg_ctl, "start", "--log=#{testpath}/log"
    begin
      system pg_bin/"createdb", "mydb"

      preset = "postgraphile/presets/amber"
      port = free_port.to_s
      query = { query: "{ __typename }" }.to_json
      with_test_process(bin/"postgraphile", "--connection", "postgres:///mydb", "--preset", preset, "--port", port) do
        output = shell_output("curl --silent --show-error --fail --retry 5 --retry-connrefused --retry-delay 1 " \
                              "--header 'Content-Type: application/json' --data '#{query}' " \
                              "http://localhost:#{port}/graphql")
        assert_equal "Query", JSON.parse(output).dig("data", "__typename")
      end
    ensure
      system pg_ctl, "stop"
    end
  end
end
