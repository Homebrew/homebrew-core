class Dolt < Formula
  desc "Git for Data"
  homepage "https://www.dolthub.com"
  url "https://github.com/dolthub/dolt/archive/refs/tags/v2.8.4.tar.gz"
  sha256 "d32d61714abd40ac99cca3d6579c9df2bd6e0d91a956bafc29c68ebc7a8a4d20"
  license "Apache-2.0"
  version_scheme 1
  compatibility_version 1
  head "https://github.com/dolthub/dolt.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "d4f2004e3e0d4ecea5dbaa847086697b5f695efa644284f52a4028da9be8a17b"
    sha256 cellar: :any, arm64_golden_gate: "e30bb560528f962e96f2877e01458681acd599a823f318e3d56a9673865b7d3b"
    sha256 cellar: :any, arm64_tahoe:       "824bce1f7396075f81d665377d91822557600c9aad44df75b192206f3338b561"
    sha256 cellar: :any, arm64_sequoia:     "2fded2a606e7b1aca57d4fb80f14bcfe5184e30aed15cdfda094a519037c5afe"
    sha256 cellar: :any, arm64_linux:       "1090ecf4c7a7103889a61c18bbe27dfc04e9774b0c5c1bbd7794fb0d0a500f24"
    sha256 cellar: :any, x86_64_linux:      "b7c4c63862b80268670a71b06d79bd4d31b1b69b5b3288e58ae780272e9f5b26"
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
