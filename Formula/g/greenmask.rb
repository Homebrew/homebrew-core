class Greenmask < Formula
  desc "PostgreSQL dump and obfuscation tool"
  homepage "https://www.greenmask.io/"
  url "https://github.com/GreenmaskIO/greenmask/archive/refs/tags/v0.3.1.tar.gz"
  sha256 "a2fc5ac39a067581a984105c0576b521a4e864f9f1aff0bde3497242094332c6"
  license "Apache-2.0"
  head "https://github.com/GreenmaskIO/greenmask.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "6ba5e6a107bf626abc66e850569d8c575dc7a615ab3aae7f36583859a0f8eef4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4fa299204ca980b0b7aa7c151047893ce9e7b5c94e04a4327bd863de725cc7c2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4fa299204ca980b0b7aa7c151047893ce9e7b5c94e04a4327bd863de725cc7c2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4fa299204ca980b0b7aa7c151047893ce9e7b5c94e04a4327bd863de725cc7c2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7410477fb78991be799c608720a562ede03c3a9a6fd2b9b9091c36fc4e9a8416"
    sha256 cellar: :any,                 x86_64_linux:      "df6b682a8ac6c85b8ec357a2338b97a0719dae1dd677332608a86fe4aa66864d"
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
