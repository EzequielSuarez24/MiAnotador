/*
  Warnings:

  - Added the required column `fechaDesde` to the `Nota` table without a default value. This is not possible if the table is not empty.
  - Added the required column `fechaHasta` to the `Nota` table without a default value. This is not possible if the table is not empty.

*/
-- RedefineTables
PRAGMA defer_foreign_keys=ON;
PRAGMA foreign_keys=OFF;
CREATE TABLE "new_Nota" (
    "id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    "titulo" TEXT NOT NULL,
    "descripcion" TEXT NOT NULL,
    "etiqueta" TEXT NOT NULL,
    "archivada" BOOLEAN NOT NULL DEFAULT false,
    "creadoEn" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "fechaDesde" TEXT NOT NULL,
    "fechaHasta" TEXT NOT NULL,
    "usuarioId" INTEGER NOT NULL,
    CONSTRAINT "Nota_usuarioId_fkey" FOREIGN KEY ("usuarioId") REFERENCES "Usuario" ("id") ON DELETE RESTRICT ON UPDATE CASCADE
);
INSERT INTO "new_Nota" ("archivada", "creadoEn", "descripcion", "etiqueta", "id", "titulo", "usuarioId") SELECT "archivada", "creadoEn", "descripcion", "etiqueta", "id", "titulo", "usuarioId" FROM "Nota";
DROP TABLE "Nota";
ALTER TABLE "new_Nota" RENAME TO "Nota";
PRAGMA foreign_keys=ON;
PRAGMA defer_foreign_keys=OFF;
