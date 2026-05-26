import type { Context } from 'hono'
import { existInEnv, getEnv } from './utils.ts'

const PLUGIN_REGION_TARGETS_ENV = 'PLUGIN_REGION_TARGETS'

export interface PluginRegion {
  name: string
  envName: string
  url: string
}

export const PLUGIN_REGIONS: PluginRegion[] = [
  { name: 'eu', envName: 'appdeploy_plugin-eu-prod', url: 'https://plugin.eu.appdeploy.app/ok' },
  { name: 'me', envName: 'appdeploy_plugin-me-prod', url: 'https://plugin.me.appdeploy.app/ok' },
  { name: 'hk', envName: 'appdeploy_plugin-hk-prod', url: 'https://plugin.hk.appdeploy.app/ok' },
  { name: 'jp', envName: 'appdeploy_plugin-jp-prod', url: 'https://plugin.jp.appdeploy.app/ok' },
  { name: 'as', envName: 'appdeploy_plugin-as-prod', url: 'https://plugin.as.appdeploy.app/ok' },
  { name: 'na', envName: 'appdeploy_plugin-na-prod', url: 'https://plugin.na.appdeploy.app/ok' },
  { name: 'af', envName: 'appdeploy_plugin-af-prod', url: 'https://plugin.af.appdeploy.app/ok' },
  { name: 'oc', envName: 'appdeploy_plugin-oc-prod', url: 'https://plugin.oc.appdeploy.app/ok' },
  { name: 'sa', envName: 'appdeploy_plugin-sa-prod', url: 'https://plugin.sa.appdeploy.app/ok' },
]

function isPluginRegion(value: unknown): value is PluginRegion {
  if (!value || typeof value !== 'object')
    return false

  const region = value as Record<string, unknown>
  return typeof region.name === 'string'
    && typeof region.envName === 'string'
    && typeof region.url === 'string'
    && region.url.length > 0
}

function parsePluginRegions(rawRegions: string) {
  const parsed = JSON.parse(rawRegions) as unknown

  if (!Array.isArray(parsed) || !parsed.every(isPluginRegion) || !parsed.length)
    throw new Error('Invalid plugin region targets')

  return parsed
}

export function getConfiguredPluginRegions(c: Context) {
  if (!existInEnv(c, PLUGIN_REGION_TARGETS_ENV))
    return PLUGIN_REGIONS

  return parsePluginRegions(getEnv(c, PLUGIN_REGION_TARGETS_ENV))
}
