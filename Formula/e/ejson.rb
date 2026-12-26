class Ejson < Formula
  desc "Small library to manage encrypted secrets using asymmetric encryption"
  homepage "https://github.com/Shopify/ejson"
  url "https://github.com/Shopify/ejson/archive/refs/tags/v1.7.2.tar.gz"
  sha256 "d988456421b23c47910cd49b6cc38ca7ee77afc3c62a08c6848d7a4dc672b909"
  license "MIT"
  compatibility_version 1

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.VERSION=#{version}"), "./cmd/ejson"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ejson --version")

    ENV["EJSON_KEYDIR"] = (testpath/"keys").mkpath
    public_key = shell_output("#{bin}/ejson keygen -w").strip
    database_username = "1234username"
    database_password = "1234password"
    ejson_file = testpath/"test.ejson"
    ejson_file.write({ _public_key: public_key, _database_username: database_username, database_password: }.to_json)
    system bin/"ejson", "encrypt", ejson_file

    encrypted_contents = JSON.parse(ejson_file.read)
    decrypted_contents = JSON.parse(shell_output("#{bin}/ejson decrypt #{ejson_file}"))

    assert_match database_username, encrypted_contents["_database_username"]
    refute_match database_password, encrypted_contents["database_password"]
    assert_match database_password, decrypted_contents["database_password"]
  end
end
