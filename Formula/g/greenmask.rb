class Greenmask < Formula
  desc "PostgreSQL dump and obfuscation tool"
  homepage "https://www.greenmask.io/"
  url "https://github.com/GreenmaskIO/greenmask/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "7d11c08824597b1b390a44ad391ace095371bb33ff26e3e60eba600f1b83d008"
  license "Apache-2.0"
  head "https://github.com/GreenmaskIO/greenmask.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "e82d094c1ecd382164b1825b1c8db948cfbba6157b358788102b13a3c63a7676"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1b157f232939f7bb47f7367948707dbf70c2992f4f1b2b4d7a973b247ba27b5c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1b157f232939f7bb47f7367948707dbf70c2992f4f1b2b4d7a973b247ba27b5c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1b157f232939f7bb47f7367948707dbf70c2992f4f1b2b4d7a973b247ba27b5c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "27bbc42584573c842a8c810adc71274f63e2471ff06feff2f9f67978d708f761"
    sha256 cellar: :any,                 x86_64_linux:      "81a0e8ef7b9e8d44deaa06a57b714b831c51723aa52c2073c2294df4ea0a1636"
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
