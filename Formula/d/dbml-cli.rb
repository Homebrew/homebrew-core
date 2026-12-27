class DbmlCli < Formula
  desc "Convert DBML file to SQL and vice versa"
  homepage "https://www.dbml.org/cli/"
  url "https://registry.npmjs.org/@dbml/cli/-/cli-13.1.1.tgz"
  sha256 "7705cae2e9df7742ab49b3f16c4700dcd901511ae768ae10628f1be888e1557a"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "aa8815ed5f2259c0b082fc542dbc407eaa996bfef585f516b46831b967d0b4d0"
    sha256 cellar: :any,                 arm64_golden_gate: "8e875f01d70c92701bff39ae8318dc4a56823a752fbc8ffdb22acab734cb215d"
    sha256 cellar: :any,                 arm64_tahoe:       "8e875f01d70c92701bff39ae8318dc4a56823a752fbc8ffdb22acab734cb215d"
    sha256 cellar: :any,                 arm64_sequoia:     "8e875f01d70c92701bff39ae8318dc4a56823a752fbc8ffdb22acab734cb215d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "088a5fbcb9a83bb322d5745ac58c25d61d7531f8639e8be0044623c7f31fde91"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "48207245175bfaeb68475c3f5845d1d50998c3712185e45789c33f3f2361e997"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    # Remove incompatible pre-built binaries
    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    node_modules = libexec/"lib/node_modules/@dbml/cli/node_modules"
    node_modules.glob("oracledb/build/Release/oracledb-*.node").each do |f|
      rm(f) unless f.basename.to_s.match?("#{os}-#{arch}")
    end

    suffix = OS.linux? ? "-gnu" : ""
    node_modules.glob("snowflake-sdk/dist/lib/minicore/binaries/sf_mini_core_*.node").each do |f|
      rm(f) unless f.basename.to_s.match?("#{os}-#{arch}#{suffix}")
    end

    deuniversalize_machos node_modules/"fsevents/fsevents.node" if OS.mac?
  end

  test do
    sql_file = testpath/"test.sql"
    sql_file.write <<~SQL
      CREATE TABLE "staff" (
        "id" INT PRIMARY KEY,
        "name" VARCHAR,
        "age" INT,
        "email" VARCHAR
      );
    SQL

    expected_dbml = <<~SQL
      Table "staff" {
        "id" INT [pk]
        "name" VARCHAR
        "age" INT
        "email" VARCHAR
      }
    SQL

    assert_match version.to_s, shell_output("#{bin}/dbml2sql --version")
    assert_equal expected_dbml, shell_output("#{bin}/sql2dbml #{sql_file}").chomp
  end
end
