class Postgraphile < Formula
  desc "GraphQL schema created by reflection over a PostgreSQL schema"
  homepage "https://www.graphile.org/postgraphile/"
  url "https://registry.npmjs.org/postgraphile/-/postgraphile-5.3.0.tgz"
  sha256 "6c97c9105123f1f5c983bb86539609a16d08fd518e61274859d98b4c4f92416c"
  license "MIT"

  bottle do
    manifest_sha256 "16cae748d1527e6ff824db964e7e5309addf28a399d160bfb9e1f91700f5db4e"
    sha256 cellar: :any_skip_relocation, all: "474a2d761942bacd22c4bbdcfe9427b2c1990d5b0ee79f9fc42f53416bdff37d"
  end

  depends_on "postgresql@19" => :test
  depends_on "node"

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
