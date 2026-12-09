class GraphqlInspector < Formula
  desc "Validate schema, get schema change notifications, validate operations, and more"
  homepage "https://the-guild.dev/graphql/inspector"
  url "https://registry.npmjs.org/@graphql-inspector/cli/-/cli-8.0.0.tgz"
  sha256 "e6155a30d504059c02c083efdc164400d5108f0ddc6f8d5ed37196406f7f4db4"
  license "MIT"

  bottle do
    manifest_sha256 "b1cb61323cf67ec543813656b5eda536fcba1043a5aca869ac2c36bf151bff27"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c4a0945c7686aa20a12b493d424acdbfd27d9dbae282e7868419cd410432c6ca"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "25ff594b630c4748d5de3f5b772136f18eb71b8988421d145f00194b68f46957"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "25ff594b630c4748d5de3f5b772136f18eb71b8988421d145f00194b68f46957"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "dbfaa92ce0ee7b90812fd82eceafaab1c4fae7b32a5248b43452ddefbd463e71"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "dbfaa92ce0ee7b90812fd82eceafaab1c4fae7b32a5248b43452ddefbd463e71"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    (testpath/"oldSchema.graphql").write <<~GRAPHQL
      type Query {
        hello: String
      }
    GRAPHQL

    (testpath/"newSchema.graphql").write <<~GRAPHQL
      type Query {
        hello: String
        world: String
      }
    GRAPHQL

    diff_output = shell_output("#{bin}/graphql-inspector diff oldSchema.graphql newSchema.graphql")
    assert_match "Object field Query.world was added", diff_output
    assert_match "No breaking changes detected", diff_output

    system bin/"graphql-inspector", "introspect", "oldSchema.graphql"
    assert_path_exists "graphql.schema.json"
  end
end
