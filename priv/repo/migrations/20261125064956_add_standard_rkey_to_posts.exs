defmodule Newton.Repo.Migrations.AddStandardRkeyToPosts do
  use Ecto.Migration

  import Ecto.Query

  def up do
    alter table(:posts) do
      add :standard_rkey, :string
    end

    flush()

    for {id, inserted_at} <- repo().all(from(p in "posts", select: {p.id, p.inserted_at})) do
      rkey = inserted_at |> DateTime.from_naive!("Etc/UTC") |> Newton.Standard.TID.from_datetime()
      repo().update_all(from(p in "posts", where: p.id == ^id), set: [standard_rkey: rkey])
    end

    alter table(:posts) do
      modify :standard_rkey, :string, null: false
    end

    create unique_index(:posts, [:standard_rkey])
  end

  def down do
    alter table(:posts) do
      remove :standard_rkey
    end
  end
end
