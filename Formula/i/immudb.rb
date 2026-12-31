class Immudb < Formula
  desc "Lightweight, high-speed immutable database"
  homepage "https://immudb.io/"
  url "https://github.com/codenotary/immudb/archive/refs/tags/v1.12.6.tar.gz"
  sha256 "d7e41fae89f7700d32084eb313fb6554e5e3fe91d6f602cbd1acf69e2f678d27"
  license "Apache-2.0"
  head "https://github.com/codenotary/immudb.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "9e39a59ee88a928929d191394c6a168c5b17fdfee30333a5a680871731538bb9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "da8fa594caf70721198b09e3b2ddc4b7249b834b43a6a0cd2fbbfaa394ee3b52"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "84f54eacd38c993d1e165505b2876f97f0f1196a6fa936fd952369f47a8240f6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "aa9ef758a7ba412ca7ef229471a5757f51d02332e8b83d226f058b54cc0bf5e4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fb4734f24a420bc86b2c0a275f7f42d7d070297c20db11531ceb87309a07656a"
    sha256 cellar: :any,                 x86_64_linux:      "064ae8c5497eb07878f71d39c34c2cdccc4f71a69c175f5f6d17b90918bc360a"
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
