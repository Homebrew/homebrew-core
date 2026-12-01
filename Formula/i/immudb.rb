class Immudb < Formula
  desc "Lightweight, high-speed immutable database"
  homepage "https://immudb.io/"
  url "https://github.com/codenotary/immudb/archive/refs/tags/v1.12.2.tar.gz"
  sha256 "67548f96d9b9a1c337a8b424a62c8d330694260b721ca31b98cee060b29773f1"
  license "Apache-2.0"
  head "https://github.com/codenotary/immudb.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "8df74abfb36b57c7d8fde3e7c06970ce2c1d24d63ea1a25d2ac1a321b598cbb5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8b82450ee8570c2c54664b24cfce4489a1a82217df58810fad8bacf5ffe4faed"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "21011dc3d8442fecf6f0cb0cf7e08164b2cd9fcd1029b7604e64f61db5b7703b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "15bfcd440a4a8ae394bc6859f119e72ea3179c1f3f8080bed7d74bb7c89f8846"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7fae13c99ec4dc023917ce1ce239d8f344151d81fe83fcbb0487e830164f22b2"
    sha256 cellar: :any,                 x86_64_linux:      "4a7afa01e725910027a5b35e87dfe5974aa475f52be4ca98378d1fdfb3f81465"
  end

  depends_on "go" => :build

  def install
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
