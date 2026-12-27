class Dolt < Formula
  desc "Git for Data"
  homepage "https://www.dolthub.com"
  url "https://github.com/dolthub/dolt/archive/refs/tags/v2.9.1.tar.gz"
  sha256 "893cfb9deb2812196c7f5a44721c82a0f7cf1163fbd192e120fe94eaeea5f90a"
  license "Apache-2.0"
  version_scheme 1
  compatibility_version 1
  head "https://github.com/dolthub/dolt.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "f4c574441574bf3a344c654505db193fd506b975ad1f2679fb6dfbe8c1815f4c"
    sha256 cellar: :any, arm64_golden_gate: "3cf1e17d0a9303f5ebd6e6f4752e0cf31acac308f5ead9774c3ed9364086ca91"
    sha256 cellar: :any, arm64_tahoe:       "342ac090c3ad707e78e782ed69beee5631e49455e3dfe7a205de9b170967f1dc"
    sha256 cellar: :any, arm64_sequoia:     "fb63aa4958d13eb8802aa28b886487f9d1c43cc84a56517aa4c86db404cfc43d"
    sha256 cellar: :any, arm64_linux:       "594469170afd3b1e37f30935cf2b393768e8f5c41f88515fec88638a4c09e8a6"
    sha256 cellar: :any, x86_64_linux:      "76780c78f91fdf71f0c8c8c84f30d7b674656cd6403643feca55097760bcc406"
  end

  depends_on "go" => :build
  depends_on "icu4c@79"

  deny_network_access!

  def fetch
    system "go", "mod", "download", "-C", "go"
  end

  def install
    ENV["CGO_ENABLED"] = "1"

    system "go", "build", "-C", "go", *std_go_args, "./cmd/dolt"

    (etc/"dolt").mkpath
    touch etc/"dolt/config.yaml"
  end

  service do
    run [opt_bin/"dolt", "sql-server", "--config", etc/"dolt/config.yaml"]
    keep_alive true
    log_path var/"log/dolt.log"
    error_log_path var/"log/dolt.error.log"
    working_dir var/"dolt"
  end

  test do
    ENV["DOLT_ROOT_PATH"] = testpath

    mkdir "state-populations" do
      system bin/"dolt", "init", "--name", "test", "--email", "test"
      system bin/"dolt", "sql", "-q", "create table state_populations ( state varchar(14), primary key (state) )"
      assert_match "state_populations", shell_output("#{bin}/dolt sql -q 'show tables'")
    end
  end
end
