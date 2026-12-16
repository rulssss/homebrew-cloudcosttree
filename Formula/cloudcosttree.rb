class Cloudcosttree < Formula
  desc "Estimate AWS infrastructure costs in a hierarchical tree before you apply"
  homepage "https://cloudcosttree.com"
  # version is inferred from the release URL below (redundant to also set it
  # explicitly, per `brew audit`). :cannot_represent is Homebrew's own
  # documented way to mark a license no single SPDX id describes: the
  # official binary is the Apache-2.0 open-source core plus proprietary
  # CloudCostTree Roots features; see
  # https://github.com/rulssss/cloudcosttree/blob/main/LICENSE
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.43/cloudcosttree-darwin-arm64"
      sha256 "f300da6f52834221e78aafe02d3a1b74d2f9931ac7b6592ba29099f1926803a5"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.43/cloudcosttree-darwin-amd64"
      sha256 "55e2d6d08636e983d979d6a7f03425c489398f60266800f48fd8ee65c57e9c55"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.43/cloudcosttree-linux-arm64"
      sha256 "e07cae958cf4ff9032e07f08142201f8b7b45303a205b0e1217bb9d0b5be0ec3"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.43/cloudcosttree-linux-amd64"
      sha256 "937495b6d7510b3df8a23724e80b68c6c04e49085f71b5516f448976d50cb06c"
    end
  end

  # The bundled price catalog (see the main repo's README: "data/prices.json
  # travels with it, so a plain analyze/tree/diff run needs no AWS account").
  # Installed at bin/data/prices.json, alongside the binary -- DefaultPricesPath
  # (pkg/cost/catalog.go) checks <dir of the running executable>/data/prices.json
  # as its second-priority lookup, and Go's os.Executable() resolves through
  # Homebrew's opt/bin symlink to the real Cellar path, confirmed by testing
  # this exact layout locally before publishing. `brew audit` flags this as
  # "non-executable file in bin" -- a deliberate exception, not an oversight:
  # moving prices.json to the "correct" pkgshare location would mean the
  # binary can't find it without a wrapper script or an explicit --prices
  # flag on every invocation, defeating the whole "just works out of the
  # box" point of bundling it. This is a personal tap, not a homebrew-core
  # submission, so this style warning doesn't block anything.
  resource "prices" do
    url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.43/prices.json"
    sha256 "47a6729912db17fd0d4129fcb98023379244b33597ac957b3244b03bd11fb51e"
  end

  def install
    bin.install Dir["cloudcosttree-*"].first => "cloudcosttree"
    resource("prices").stage do
      (bin/"data").install "prices.json"
    end
  end

  test do
    system "#{bin}/cloudcosttree", "--help"
  end
end
