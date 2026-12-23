class Immudb < Formula
  desc "Lightweight, high-speed immutable database"
  homepage "https://immudb.io/"
  url "https://github.com/codenotary/immudb/archive/refs/tags/v1.12.5.tar.gz"
  sha256 "fd480c7533fbc3871ca0e3707c903bfde9b654a23f610178251e9f984f646bf1"
  license "Apache-2.0"
  head "https://github.com/codenotary/immudb.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "669801e1837cef725283bdd7d6c07083f4d8c727328b158fca723ca45d07408d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "30a152d61d3d01e0e7c02bc638fe3df2c5db96e0e1b60a5d0980cb4c71caa59b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "07c36868c4394c6b56d7f14151ad7a2cab936d143bb13658823f1db2884eaa5f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6bbb7ff019873728b66872ddcdcf5eefb08afb4e9d4ce60801616f3798f20fbb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "01d79e9de6d6941c5843eb1ec70e90d3462b639f47552fb6236e6b0412910ad6"
    sha256 cellar: :any,                 x86_64_linux:      "766b4dd21469ae2c18022dc503581da72cce2d9e38b09afbf15ae97ed88cfcee"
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
