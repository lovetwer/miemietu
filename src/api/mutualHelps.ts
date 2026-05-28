import { get, post, put, del } from './request'

export function getMutualHelps(params?: { page?: number; size?: number; platform?: string; status?: string }) {
  return get('/mutual-helps', params as Record<string, string | number | undefined>)
}

export function getMutualHelp(id: number) {
  return get(`/mutual-helps/${id}`)
}

export function createMutualHelp(data: {
  platform: string; title: string; link_url: string;
  description?: string; reward_points?: number; max_proofs?: number;
}) {
  return post('/mutual-helps', data)
}

export function deleteMutualHelp(id: number) {
  return del(`/mutual-helps/${id}`)
}

export function submitProof(helpId: number, data: { proof_image?: string; description?: string }) {
  return post(`/mutual-helps/${helpId}/proofs`, data)
}

export function approveProof(helpId: number, proofId: number) {
  return put(`/mutual-helps/${helpId}/proofs/${proofId}/approve`)
}

export function rejectProof(helpId: number, proofId: number) {
  return put(`/mutual-helps/${helpId}/proofs/${proofId}/reject`)
}

export function getPendingProofsCount() {
  return get('/mutual-helps/pending-count')
}
