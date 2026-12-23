class Immudb < Formula
  desc "Lightweight, high-speed immutable database"
  homepage "https://immudb.io/"
  url "https://github.com/codenotary/immudb/archive/refs/tags/v1.12.4.tar.gz"
  sha256 "5733ad290e42cedfbec212dbf740954f50aca41e530bb879b42d38814ebbc2ae"
  license "Apache-2.0"
  head "https://github.com/codenotary/immudb.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "dcc0608a89f76dbc8c1594a9a9ab294c6ea1f458c12c52c09943b15641eb7ddd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1b37261b4bb91da0a5fb674be4d5f07d4493372b99e1b957773de269fa6cb571"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e2e50a23b086555241dc96c36d6d5b25f2066242c6d3a94b043e95948021308d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e1078a0f7e1645b0e08807e75b38f47c08623523c2eaf863dad70e84c8fe8fd0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0ec10e2e336a0ef18d3d8438bee90cd26de9c4cc1c64b206f3a747ba7d121a2c"
    sha256 cellar: :any,                 x86_64_linux:      "e8c05d141ecf40d0c3079119eafc129012e5ee5ed776e605eef76197cbd4fcf9"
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
