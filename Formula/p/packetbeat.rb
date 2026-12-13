class Packetbeat < Formula
  desc "Lightweight Shipper for Network Data"
  homepage "https://www.elastic.co/products/beats/packetbeat"
  url "https://github.com/elastic/beats.git",
      tag:      "v9.6.0",
      revision: "65c673ed2474c0d30a862712d7d5289c0f169e9a"
  license "Apache-2.0"
  head "https://github.com/elastic/beats.git", branch: "main"

  bottle do
    manifest_sha256 "c0e5c8f41039d817a10960046f40750397afedbdc6d6d4b7087975ae47d4abeb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "77f7e416f3ec5b1bea335f7e1aba0b47dc7e4e43b374e3dcae9875003aade105"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f83b2539cb4c624dced2f076d696e6a673e718d11dcb9dd09b5b12346ad34b9a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d8dd5b533c5fda05268827b2d4461bce08993df516e5d7c8c46a81ad27f8d516"
    sha256 cellar: :any,                 arm64_linux:       "3267e9e944bd94a8233daaef66b30d2a42de1b366eebedec1ff098871d09c38e"
    sha256 cellar: :any,                 x86_64_linux:      "8aa7414d0fab69bf56bd9e6498e35046b64266b1730909cd04fcf629e73d0a79"
  end

  depends_on "go" => :build
  depends_on "mage" => :build

  uses_from_macos "libpcap"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    # remove non open source files
    rm_r("x-pack")

    # remove requirements.txt files so that build fails if venv is used.
    # currently only needed by docs/tests
    rm buildpath.glob("**/requirements.txt")

    cd "packetbeat" do
      # don't build docs because we aren't installing them and allows avoiding venv
      inreplace "magefile.go", ", includeList, fieldDocs)", ", includeList)"

      system "mage", "-v", "build"
      system "mage", "-v", "update"

      inreplace "packetbeat.yml", "packetbeat.interfaces.device: any", "packetbeat.interfaces.device: en0"

      pkgetc.install Dir["packetbeat.*"], "fields.yml"
      (libexec/"bin").install "packetbeat"
      prefix.install "_meta/kibana"
    end

    (bin/"packetbeat").write <<~SH
      #!/bin/sh
      exec #{libexec}/bin/packetbeat \
        --path.config #{etc}/packetbeat \
        --path.data #{var}/lib/packetbeat \
        --path.home #{prefix} \
        --path.logs #{var}/log/packetbeat \
        "$@"
    SH

    chmod 0555, bin/"packetbeat" # generate_completions_from_executable fails otherwise
    generate_completions_from_executable(bin/"packetbeat", "completion", shells: [:bash, :zsh])
  end

  service do
    run opt_bin/"packetbeat"
  end

  test do
    eth = if OS.mac?
      "en"
    else
      "eth"
    end
    assert_match "0: #{eth}0", shell_output("#{bin}/packetbeat devices")
    assert_match version.to_s, shell_output("#{bin}/packetbeat version")
  end
end
