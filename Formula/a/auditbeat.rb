class Auditbeat < Formula
  desc "Lightweight Shipper for Audit Data"
  homepage "https://www.elastic.co/beats/auditbeat"
  url "https://github.com/elastic/beats.git",
      tag:      "v9.6.0",
      revision: "65c673ed2474c0d30a862712d7d5289c0f169e9a"
  license "Apache-2.0"
  head "https://github.com/elastic/beats.git", branch: "main"

  bottle do
    manifest_sha256 "0b9ce61b16a207488514cffdd49b324dd9b84aab5c57170c89c2aa269c12950d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "79710f647a603f5f1b54a9ffd1c8003c1ac5ceb88f8cc524aa07392c91096149"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "da47d5880adacf54ed9b0e476bbc385a559d8191b4bff2382a02c82d29bdb0e6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "778d4f565a3df3efa47ce025b6582ac8530cd10c857710598483108cc1281b87"
    sha256 cellar: :any,                 arm64_linux:       "ca6ee4389e772fe084fd613c238f2d8ca29286220ecd66ca58f713f58577b4be"
    sha256 cellar: :any,                 x86_64_linux:      "87802c19e33f3183b3433a6649c0bedc53d5f1682767f898089db12bdad982ff"
  end

  depends_on "go" => :build
  depends_on "mage" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    # remove non open source files
    rm_r("x-pack")

    cd "auditbeat" do
      # don't build docs because it would fail creating the combined OSS/x-pack
      # docs and we aren't installing them anyway
      inreplace "magefile.go", "devtools.GenerateModuleIncludeListGo, Docs)",
                               "devtools.GenerateModuleIncludeListGo)"

      system "mage", "-v", "build"
      system "mage", "-v", "update"

      pkgetc.install Dir["auditbeat.*", "fields.yml"]
      (libexec/"bin").install "auditbeat"
      prefix.install "build/kibana"
    end

    (bin/"auditbeat").write <<~SHELL
      #!/bin/sh
      exec #{libexec}/bin/auditbeat \
        --path.config #{etc}/auditbeat \
        --path.data #{var}/lib/auditbeat \
        --path.home #{prefix} \
        --path.logs #{var}/log/auditbeat \
        "$@"
    SHELL

    chmod 0555, bin/"auditbeat"
    generate_completions_from_executable(bin/"auditbeat", "completion", shells: [:bash, :zsh])

    (var/"lib/auditbeat").mkpath
    (var/"log/auditbeat").mkpath
  end

  service do
    run opt_bin/"auditbeat"
  end

  test do
    (testpath/"files").mkpath
    (testpath/"config/auditbeat.yml").write <<~YAML
      auditbeat.modules:
      - module: file_integrity
        paths:
          - #{testpath}/files
      output.file:
        path: "#{testpath}/auditbeat"
        filename: auditbeat
    YAML

    with_test_process(bin/"auditbeat", "--path.config", testpath/"config", "--path.data", testpath/"data") do
      sleep 5
      touch testpath/"files/touch"
      sleep 10

      assert_path_exists testpath/"data/beat.db"

      output = JSON.parse((testpath/"data/meta.json").read)
      assert_includes output, "first_start"
    end
  end
end
