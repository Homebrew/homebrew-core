class Filebeat < Formula
  desc "File harvester to ship log files to Elasticsearch or Logstash"
  homepage "https://www.elastic.co/products/beats/filebeat"
  url "https://github.com/elastic/beats.git",
      tag:      "v9.6.0",
      revision: "65c673ed2474c0d30a862712d7d5289c0f169e9a"
  # Outside of the "x-pack" folder, source code in a given file is licensed
  # under the Apache License Version 2.0
  license "Apache-2.0"
  head "https://github.com/elastic/beats.git", branch: "main"

  bottle do
    manifest_sha256 "0f541ae4ebe207d9a4754e9c81be8b7b375469d1e9b581cfcbcca25ee1865cce"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f7ed63d13273f45e8dc064c09ff7fc3d6fe4f1a3179183db39182240542a946c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9d1996a70ea2cf99712f1d285e2bfe57aa4cc45dd2f11434a28d4ccf48511c24"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c20afda8d119171ff1c9f356c29b6e957b57deab2201c76f0003d09a48b4fefb"
    sha256 cellar: :any,                 arm64_linux:       "a4bcf8d3cf96dc7df4c85aa2f26505e309135bf8d33f49493af21106614d2576"
    sha256 cellar: :any,                 x86_64_linux:      "31402afde6beccf08077db36784c68892a2a842848e4feb18e1dbb62d02db6e2"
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

    # remove requirements.txt files so that build fails if venv is used.
    # currently only needed by docs/tests
    rm buildpath.glob("**/requirements.txt")

    cd "filebeat" do
      # don't build docs because it would fail creating the combined OSS/x-pack
      # docs and we aren't installing them anyway
      inreplace "magefile.go", /GenerateModuleIncludeListGo, fieldDocs,\s*filebeat\.CollectDocs,/,
                               "GenerateModuleIncludeListGo,"

      system "mage", "-v", "build"
      system "mage", "-v", "update"

      pkgetc.install Dir["filebeat.*"], "fields.yml", "modules.d"
      (pkgetc/"module").install Dir["build/package/modules/*"]
      (libexec/"bin").install "filebeat"
      prefix.install "build/kibana"
    end

    (bin/"filebeat").write <<~SH
      #!/bin/sh
      exec #{libexec}/bin/filebeat \
        --path.config #{etc}/filebeat \
        --path.data #{var}/lib/filebeat \
        --path.home #{prefix} \
        --path.logs #{var}/log/filebeat \
        "$@"
    SH

    chmod 0555, bin/"filebeat" # generate_completions_from_executable fails otherwise
    generate_completions_from_executable(bin/"filebeat", "completion", shells: [:bash, :zsh])
  end

  service do
    run opt_bin/"filebeat"
  end

  test do
    log_file = testpath/"test.log"
    touch log_file

    (testpath/"filebeat.yml").write <<~YAML
      filebeat:
        inputs:
          -
            paths:
              - #{log_file}
            scan_frequency: 0.1s
      output:
        file:
          path: #{testpath}
    YAML

    (testpath/"log").mkpath
    (testpath/"data").mkpath

    with_test_process(bin/"filebeat", "-c", testpath/"filebeat.yml",
                      "--path.config", testpath/"filebeat",
                      "--path.home=#{testpath}",
                      "--path.logs", testpath/"log",
                      "--path.data", testpath) do
      sleep 1
      log_file.append_lines "foo bar baz"
      sleep 5

      assert_path_exists testpath/"meta.json"
      assert_path_exists testpath/"registry/filebeat"
    end
  end
end
