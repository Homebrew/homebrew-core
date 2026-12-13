class Greenmask < Formula
  desc "PostgreSQL dump and obfuscation tool"
  homepage "https://www.greenmask.io/"
  url "https://github.com/GreenmaskIO/greenmask/archive/refs/tags/v0.3.2.tar.gz"
  sha256 "dcfbee027094c058fcc9af114d5814e9f7e716888078a641d7731600d741ff9c"
  license "Apache-2.0"
  head "https://github.com/GreenmaskIO/greenmask.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "9b4fe37fdd3ec3227795918bfc4bc160165bfd8149388115b98533f2bfedb734"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4e510f6b874a717dfb01855616520db56c305d8d2537e34969a3cd0e56153264"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4e510f6b874a717dfb01855616520db56c305d8d2537e34969a3cd0e56153264"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4e510f6b874a717dfb01855616520db56c305d8d2537e34969a3cd0e56153264"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "756b46f6e7c2bef446182ba2f01c6deaed1b21f2c1a9ea77f5805fb0aa8c2680"
    sha256 cellar: :any,                 x86_64_linux:      "6749e1c2cd2648bd15236843a3ee655a7a3110f08aa203b5c1b6a66a99648a9b"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/greenmaskio/greenmask/cmd/greenmask/cmd.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:, tags: "viper_bind_struct"), "./cmd/greenmask"

    generate_completions_from_executable(bin/"greenmask", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/greenmask -v")

    (testpath/"config.yml").write <<~YAML
      common:
        pg_bin_path: "/usr/lib/postgresql/16/bin"
        tmp_dir: "/tmp"

      storage:
        s3:
          endpoint: "http://playground-storage:9000"
          bucket: "adventureworks"
          region: "us-east-1"
          access_key_id: "Q3AM3UQ867SPQQA43P2F"
          secret_access_key: "zuf+tfteSlswRu7BJ86wekitnifILbZam1KYY3TG"

      validate:
      #  resolved_warnings:
      #    - "aa808fb574a1359c6606e464833feceb"

      dump:
        pg_dump_options: # pg_dump option that will be provided
          dbname: "host=playground-db user=postgres password=example dbname=original"
          jobs: 10

        transformation: # List of tables to transform
          - schema: "humanresources" # Table schema
            name: "employee"  # Table name
            transformers: # List of transformers to apply
              - name: "NoiseDate" # name of transformers
                params: # Transformer parameters
                  ratio: "10 year 9 mon 1 day"
                  column: "birthdate" # Column parameter - this transformer affects scheduled_departure column

      restore:
        pg_restore_options: # pg_restore option (you can use the same options as pg_restore has)
          jobs: 10
          dbname: "host=playground-db user=postgres password=example dbname=transformed"
    YAML

    output = shell_output("#{bin}/greenmask --config config.yml list-transformers")
    assert_match "Generate UUID", output
    assert_match "Generates a random word", output
  end
end
