class Immudb < Formula
  desc "Lightweight, high-speed immutable database"
  homepage "https://immudb.io/"
  url "https://github.com/codenotary/immudb/archive/refs/tags/v1.12.3.tar.gz"
  sha256 "f7ce7bfa0d941b8d3c98a36a3374af3fef42ed563678b17a94e0c3c6fdc248cf"
  license "Apache-2.0"
  head "https://github.com/codenotary/immudb.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "c1558f8684b86529ac01a1fabbea8a3ca9b1bd9011462e91dfcbc5cd8501f441"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8ffdaa8da0126778b6c7695f97f5331dddb63498144ea3645a6f702a657b614c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fcb8658143629e60fc34106477ee4e31edf04af036a081b8b402bcd53da15e94"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "26adf49f091bc51c3694ec1048a7c9a7d3d7c51277e713064471bd4b86e175b5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "52dc5c7788e99dbf579d32073fadeefdbca91cf1208e73b3a8de17098cce7bad"
    sha256 cellar: :any,                 x86_64_linux:      "825f3a1283c170981e2e5ac33884c1bc36ea57623a804b502030eafa977a10b5"
  end

  depends_on "go" => :build

  resource "webconsole" do
    url "https://github.com/codenotary/immudb-webconsole/releases/download/v1.0.18/immudb-webconsole.tar.gz"
    sha256 "a32f6ee96b24d1d6d8b189d513887a2b1632df698c5ba4ae9b0c46b67cc7b6b3"

    livecheck do
      url "https://raw.githubusercontent.com/codenotary/immudb/refs/tags/v#{LATEST_VERSION}/Makefile"
      regex(/^DEFAULT_WEBCONSOLE_VERSION=v?(\d+(?:\.\d+)+)$/i)
    end
  end

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    (buildpath/"webconsole/dist").install resource("webconsole")

    ENV["WEBCONSOLE"] = "default"
    system "make", "all"

    %w[immudb immuclient immuadmin].each do |binary|
      bin.install binary
      generate_completions_from_executable(bin/binary, shell_parameter_format: :cobra)
    end
  end

  service do
    run opt_bin/"immudb"
    keep_alive true
    error_log_path var/"log/immudb.log"
    log_path var/"log/immudb.log"
    working_dir var/"immudb"
  end

  test do
    port = free_port

    with_test_process(bin/"immudb", "--port=#{port}") do
      sleep 3

      assert_match "immuclient", shell_output("#{bin}/immuclient version")
      assert_match "immuadmin", shell_output("#{bin}/immuadmin version")
    end
  end
end
