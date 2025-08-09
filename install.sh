#!/bin/bash

rm -rf sellup-api/node_modules 2>/dev/null || true && yarn install --cwd sellup-api/ && cd sellup-api/ && npx prisma generate && cd ../
rm -rf sellup-admin/node_modules 2>/dev/null || true && yarn install --cwd sellup-admin/
rm -rf sellup-dealer/node_modules 2>/dev/null || true && yarn install --cwd sellup-dealer/
rm -rf sellup-marketplace/node_modules 2>/dev/null || true && yarn install --cwd sellup-marketplace/
