class Dolt < Formula
  desc "Git for Data"
  homepage "https://www.dolthub.com"
  url "https://github.com/dolthub/dolt/archive/refs/tags/v2.8.0.tar.gz"
  sha256 "733cbb1cc7cdad8ea539524b0978a354ecf5743d43d93b362c7ea79a48d9d5dd"
  license "Apache-2.0"
  version_scheme 1
  compatibility_version 1
  head "https://github.com/dolthub/dolt.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "5a9b33125aafb38fc0821ed7904a1f58d5484614e0342e2b75cd537c9c5d1440"
    sha256 cellar: :any, arm64_golden_gate: "8914ca655d6a1ce706d2f6e6c65129ac527f35ec6a284ac47f122681a7a3dc69"
    sha256 cellar: :any, arm64_tahoe:       "51148a2bbe16fff5613f1a061565ee87b02f562f4dff74e117f21d3985ce91c7"
    sha256 cellar: :any, arm64_sequoia:     "9d7d4a148bcd5f1874eb20d66b83e332d58d47e8acf155d2dc9528ec9f9fb448"
    sha256 cellar: :any, arm64_linux:       "fbccd91cc68abeda83c782a4d15948a8394a59089b38f10fa61e57bfd4996075"
    sha256 cellar: :any, x86_64_linux:      "9c8dddb92564c2151e1700506c341b10467df059febe66edc13b7da2249b78a9"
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
