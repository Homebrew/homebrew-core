class Metricbeat < Formula
  desc "Collect metrics from your systems and services"
  homepage "https://www.elastic.co/beats/metricbeat"
  url "https://github.com/elastic/beats.git",
      tag:      "v9.6.0",
      revision: "65c673ed2474c0d30a862712d7d5289c0f169e9a"
  license "Apache-2.0"
  head "https://github.com/elastic/beats.git", branch: "main"

  bottle do
    manifest_sha256 "905c158942ae2310226254f121e5334a939d4d780684041efe1b0dfc3996153d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e769f4fddf1f0d224433311a7c3dad03549f36a8e321ef5b1536c86345dcb83d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "89a0498944aaa7278041b122e5b60b24daa8df242641c3ff10f92ca1decf66dd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "76b84933605ba0bf0fb0204bd6d449bcf67db6055b91cafbe43ce8110da963f2"
    sha256 cellar: :any,                 arm64_linux:       "3c6020edefff9bde1188d7b0d9f74f2f31692c7f8ce7339a0a81af2e5e75a890"
    sha256 cellar: :any,                 x86_64_linux:      "02058dbc213cce22def3fa2b81829e2a65059224e6fb17a36dd6772825b514c6"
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

    cd "metricbeat" do
      # don't build docs because it would fail creating the combined OSS/x-pack
      # docs and we aren't installing them anyway
      inreplace "magefile.go", "mg.Deps(CollectDocs, FieldsDocs)", ""

      system "mage", "-v", "build"
      system "mage", "-v", "update"

      pkgetc.install Dir["metricbeat.*", "fields.yml", "modules.d"]
      (libexec/"bin").install "metricbeat"
      prefix.install "build/kibana"
    end

    (bin/"metricbeat").write <<~SH
      #!/bin/sh
      exec #{libexec}/bin/metricbeat \
        --path.config #{etc}/metricbeat \
        --path.data #{var}/lib/metricbeat \
        --path.home #{prefix} \
        --path.logs #{var}/log/metricbeat \
        "$@"
    SH

    chmod 0555, bin/"metricbeat" # generate_completions_from_executable fails otherwise
    generate_completions_from_executable(bin/"metricbeat", "completion", shells: [:bash, :zsh])
  end

  service do
    run opt_bin/"metricbeat"
  end

  test do
    (testpath/"config/metricbeat.yml").write <<~YAML
      metricbeat.modules:
      - module: system
        metricsets: ["load"]
        period: 1s
      output.file:
        enabled: true
        path: #{testpath}/data
        filename: metricbeat
    YAML

    (testpath/"logs").mkpath
    (testpath/"data").mkpath

    with_test_process(bin/"metricbeat", "--path.config", testpath/"config", "--path.data", testpath/"data") do
      sleep 15

      output = JSON.parse((testpath/"data/meta.json").read)
      assert_includes output, "first_start"

      (testpath/"data").glob("metricbeat-*.ndjson") do |file|
        s = JSON.parse(file.read.lines.first.chomp)
        assert_match "metricbeat", s["@metadata"]["beat"]
      end
    end
  end
end
